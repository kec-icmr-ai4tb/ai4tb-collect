/// Drawing parts for the app's illustrations: one flat style, no outlines,
/// two-tone shading. People are drawn in side view, facing right, in "head
/// units" (a head is about 64 units tall). Mirror with [flip] to face left.
library;

part 'people.dart';
part 'things.dart';
part 'woman.dart';

class Skin {
  const Skin(this.base, this.shade, this.lip);
  final String base;
  final String shade;
  final String lip;
}

class HairColour {
  const HairColour(this.base, this.light);
  final String base;
  final String light;
}

class Cloth {
  const Cloth(this.base, this.shade);
  final String base;
  final String shade;
}

const skinLight = Skin('#C68E67', '#A9714D', '#7A3B2C');
const skinMedium = Skin('#A86D46', '#8C5634', '#5E2A1E');
const skinWarm = Skin('#BC7E55', '#9A623E', '#B0504A');
const skinDeep = Skin('#7E4C2C', '#663B20', '#45200F');

const hairBlack = HairColour('#1E1719', '#3C3236');

const eyeDark = '#20140F';
const gold = '#D9A033';
const mouthDark = '#4A1A17';

const kurtaTeal = Cloth('#2E8B7E', '#226C62');
const pyjamaCream = Cloth('#ECE3CF', '#D2C6AC');
const kurtaCoral = Cloth('#D4674E', '#AF4D38');
const dupattaGold = Cloth('#F3D79B', '#DDB765');
const coatWhite = Cloth('#FFFFFF', '#D5E0EC');
const salwarLavender = Cloth('#8A79C2', '#6E5FA6');
const trouserGrey = Cloth('#4A5568', '#38414F');
const shirtBlue = Cloth('#7FB2E5', '#5E95CC');
const chairNavy = Cloth('#2C4C6E', '#213A55');
const steel = '#8D9BAA';
const steelDark = '#6F7D8C';
const shoeDark = '#2A2E35';
const sandalBrown = Cloth('#7A4E2D', '#5E3A20');
const phoneBody = '#1F2A37';
const phoneScreen = '#D6E8F8';
const groundLine = '#C9D6E3';
const softDisc = '#FFFFFF';

String g(String body, {double x = 0, double y = 0, double s = 1, bool flip = false, double rotate = 0}) {
  final t = <String>[];
  if (x != 0 || y != 0) t.add('translate(${_n(x)} ${_n(y)})');
  if (rotate != 0) t.add('rotate(${_n(rotate)})');
  if (flip) {
    t.add('scale(${_n(-s)} ${_n(s)})');
  } else if (s != 1) {
    t.add('scale(${_n(s)})');
  }
  return t.isEmpty ? '<g>$body</g>' : '<g transform="${t.join(' ')}">$body</g>';
}

String path(String d, String fill, {double opacity = 1}) =>
    '<path d="$d" fill="$fill"${opacity < 1 ? ' fill-opacity="${_n(opacity)}"' : ''}/>';

String line(String d, String stroke, double width, {double opacity = 1}) =>
    '<path d="$d" fill="none" stroke="$stroke" stroke-width="${_n(width)}" stroke-linecap="round" stroke-linejoin="round"'
    '${opacity < 1 ? ' stroke-opacity="${_n(opacity)}"' : ''}/>';

String circle(double cx, double cy, double r, String fill) => '<circle cx="${_n(cx)}" cy="${_n(cy)}" r="${_n(r)}" fill="$fill"/>';

String ellipse(double cx, double cy, double rx, double ry, String fill, {double rotate = 0, double opacity = 1}) =>
    '<ellipse cx="${_n(cx)}" cy="${_n(cy)}" rx="${_n(rx)}" ry="${_n(ry)}" fill="$fill"${opacity < 1 ? ' fill-opacity="${_n(opacity)}"' : ''}'
    '${rotate != 0 ? ' transform="rotate(${_n(rotate)} ${_n(cx)} ${_n(cy)})"' : ''}/>';

String rect(double x, double y, double w, double h, String fill, {double r = 0}) =>
    '<rect x="${_n(x)}" y="${_n(y)}" width="${_n(w)}" height="${_n(h)}"${r > 0 ? ' rx="${_n(r)}"' : ''} fill="$fill"/>';

String _n(double v) {
  final s = v.toStringAsFixed(2);
  return s.contains('.') ? s.replaceFirst(RegExp(r'\.?0+$'), '') : s;
}

// ---------------------------------------------------------------- heads

enum Face { neutral, smile }

/// A man's head facing right. Origin = middle of the skull; the neck ends at y = 36.
/// With [parts] the eyebrow and lower jaw are left out, to be drawn with [brow] and
/// [jaw] as layers of their own that the app moves.
String head({
  required Skin skin,
  required HairColour hair,
  Face face = Face.neutral,
  bool moustache = false,
  bool glasses = false,
  bool parts = false,
}) {
  final b = StringBuffer()
    ..write(path('M-12.4 2 L11.4 10 L12.4 40 L-13.4 40 Z', skin.shade))
    ..write(_skull(skin, parts))
    ..write(_ear(skin));
  b
    ..write(_shortHair(hair))
    ..write(_openEye);
  if (!parts) b.write(brow(hair));
  b.write(line('M27.4 0.4 Q28.8 -1.2 30.6 0.6', skin.shade, 1.3));
  switch (face) {
    case Face.neutral:
      if (!parts) b.write(line('M27.9 8.9 L24.6 9.4', skin.lip, 1.5));
    case Face.smile:
      b.write(line('M28 8.2 Q26.4 10.9 23.4 9.6', skin.lip, 1.5));
  }
  if (moustache) {
    b.write(path('M22.4 5.4 C25 3.5 29.4 3.6 30.4 5 C29.6 7.2 25.4 7.6 22.4 7 Z', hair.base));
  }
  if (glasses) {
    b
      ..write(line('M15 -10.5 L-1.5 -8.5', '#2B2B2B', 1.4))
      ..write(
        '<rect x="15" y="-14" width="10.5" height="8.5" rx="2.4" fill="#FFFFFF" fill-opacity="0.25" stroke="#2B2B2B" stroke-width="1.5"/>',
      );
  }
  return b.toString();
}

const _chin = 'C27.6 8.6 27.6 9.4 28.2 10 C28.2 12 27.2 13 26.2 14 C26 18 23 22 17 23 C10 24 2 18 -2 12 Z';

String _skull(Skin skin, bool withoutJaw) {
  const top =
      'M-6 10 C-20 8 -27 -4 -25 -16 C-23 -32 -10 -40 4 -40 C18 -40 26 -30 26 -18 '
      'C26 -15 27 -13 28 -11 L33 -1.2 C34 1 32.4 3 29.4 3 L28.2 5 C29 6 29 7 28.2 8';
  if (withoutJaw) {
    return path('$top L27.9 8.9 L22 9.2 L21 17 C14 20 4 17 -2 12 Z', skin.base) +
        path('M27 8.9 L22 9.2 C20.4 10.6 20.6 14.6 22.6 17.4 L25 15 C26.4 13 26.8 10.6 27 8.9 Z', mouthDark);
  }
  return path('$top $_chin', skin.base) + _underChin(skin);
}

String _underChin(Skin skin) => path('M18 21 C12 22 5 17 1 11 C6 15 12 18 18 19.4 Z', skin.shade, opacity: 0.55);

/// The lower jaw for a head drawn with `parts`, closed. Turning it around [jawJoint]
/// opens the mouth.
String jaw(Skin skin) =>
    path('M-2 12 L5 6 L21 8.2 L27.8 9 $_chin', skin.base) + _underChin(skin) + line('M27.4 9.6 L23.4 9.6', skin.lip, 1.5);

/// An open mouth for a talking head; closed when squeezed flat.
String talkingMouth(Skin skin) => path('M28.4 7.6 C25.4 7.6 22.8 8.4 22.8 10 C22.8 11.8 25.4 12.6 27.9 12.2 Z', skin.lip);

String _ear(Skin skin) =>
    ellipse(-4, -3.5, 5.2, 7.6, skin.base) +
    path('M-2.6 -8.6 C-6.6 -9 -8 -3 -6.4 0.6 C-5.6 2.2 -4 2.4 -3.2 1.2 C-5 -0.6 -5 -5.6 -2.6 -8.6 Z', skin.shade);

final _openEye =
    path('M15.2 -9.4 Q19.4 -13.2 23.2 -9.8 Q19.6 -7.2 15.2 -9.4 Z', '#FFFFFF') +
    ellipse(20.2, -9.7, 1.95, 2.35, eyeDark) +
    line('M14.8 -9.6 Q19.4 -13.8 23.6 -10.2', eyeDark, 1.5);

String brow(HairColour hair) => line('M14 -15.4 Q19 -18 25 -15.8', hair.base, 2.4);

/// A closed eyelid over the eye of a head. The app squeezes it flat against the top
/// of the eye to open it.
String eyelid(Skin skin) =>
    path('M13.6 -9.4 Q19.2 -17.4 24.9 -9.8 Q19.6 -5.6 13.6 -9.4 Z', skin.base) + line('M14.8 -9.2 Q19.4 -6.4 23.5 -9.5', eyeDark, 1.6);

String _shortHair(HairColour hair) =>
    path(
      'M25 -21.5 C22.6 -27 14.4 -28.4 9.2 -25.4 C5.2 -22.4 4.2 -14.4 4.2 -5.4 L1.2 -5.4 '
      'C0.6 -10.4 -1.8 -13.2 -5.6 -13.2 C-9 -13.2 -10.2 -8 -9.4 -2 C-8.6 3.6 -7.6 7.6 -6.4 10.8 '
      'C-16.8 10 -27.6 2 -27.4 -14.4 C-27.2 -32.4 -12.4 -44.2 6 -43.2 C18.4 -42.4 27.6 -34 25 -21.5 Z',
      hair.base,
    ) +
    path('M10 -40 C18 -45 28 -42 31 -34 C31.6 -30 30 -26.6 27.4 -24.6 C27 -30 22 -34.6 15.6 -35.4 Z', hair.base) +
    line('M14 -40 C20.6 -41.4 26.6 -38.6 28.8 -33.4', hair.light, 1.6) +
    line('M-19.5 -28 C-14 -36.5 -3 -40.5 8 -39.2', hair.light, 2.6) +
    line('M14.5 -37.6 C18.6 -36 21.6 -33.2 23 -29.6', hair.light, 2);

/// A plait hanging down the back of a head placed with [head]. Draw it before the body.
String plait(HairColour hair) {
  final b = StringBuffer()..write(path('M-14 0 C-20 4 -24 8 -24 14 L-16 14 C-14 8 -12 4 -10 2 Z', hair.base));
  for (var i = 0; i < 7; i++) {
    final y = 16.0 + i * 8.6;
    final w = 6.0 - i * 0.35;
    b
      ..write(ellipse(-20 - i * 0.6, y, w, 5.6, hair.base, rotate: i.isEven ? -18 : 18))
      ..write(
        line(
          'M${_n(-24 - i * 0.6)} ${_n(y - 1.4)} Q${_n(-20 - i * 0.6)} ${_n(y + 2.8)} ${_n(-16 - i * 0.6)} ${_n(y - 0.6)}',
          hair.light,
          1,
        ),
      );
  }
  b
    ..write(rect(-24.6, 74, 7, 4.4, '#B3261E', r: 1.6))
    ..write(path('M-24 78 L-17.6 78 L-19 86 L-21 87.6 L-22.6 86 Z', hair.base));
  return b.toString();
}

// ---------------------------------------------------------------- bodies

enum Outfit { kurta, salwar, coatSalwar, coatTrousers }

/// Where the head of a sitting person goes; use it for things drawn on the head (e.g. [mask]).
const seatedHeadY = -31.0;

Cloth _top(Outfit o) => switch (o) {
  Outfit.kurta => kurtaTeal,
  Outfit.salwar => kurtaCoral,
  Outfit.coatSalwar || Outfit.coatTrousers => coatWhite,
};

Cloth _bottom(Outfit o) => switch (o) {
  Outfit.kurta || Outfit.salwar => pyjamaCream,
  Outfit.coatSalwar => salwarLavender,
  Outfit.coatTrousers => trouserGrey,
};

String _chairBack() =>
    rect(-46, 14, 12, 98, chairNavy.base, r: 6) + rect(-46, 14, 5, 98, chairNavy.shade, r: 3) + rect(-42, 112, 5, 64, steelDark, r: 2);

String _chairSeat() =>
    rect(-40, 108, 92, 10, chairNavy.base, r: 5) +
    rect(-40, 114, 92, 4, chairNavy.shade, r: 2) +
    rect(42, 118, 5, 58, steel, r: 2) +
    rect(-36, 118, 5, 58, steel, r: 2) +
    rect(-36, 150, 80, 3.6, steelDark, r: 1.8);

String _legs(Skin skin, Outfit outfit, {required bool far}) {
  final cloth = _bottom(outfit);
  final dx = far ? -7.0 : 0.0;
  final colour = far ? cloth.shade : cloth.base;
  final b = StringBuffer();
  b.write(
    g(
      path('M-8 84 L60 86.4 C70.4 86.6 75.6 92.6 75.6 99.4 C75.6 106.4 70.6 110.6 63.4 110.6 L-8 110.6 Z', colour) +
          path('M55.6 100 C52.4 118 53.6 140 57.4 160 L71 160 C71.8 140 74.6 118 74.4 100 Z', colour),
      x: dx,
    ),
  );
  final footShade = far ? skin.shade : skin.base;
  b.write(g(_foot(skin, outfit, footShade), x: dx));
  if (!far) b.write(line('M30 99 C42 101 52 101 62 99', cloth.shade, 2, opacity: 0.8));
  return b.toString();
}

String _foot(Skin skin, Outfit outfit, String skinFill) {
  if (outfit == Outfit.coatSalwar || outfit == Outfit.coatTrousers) {
    return path(
          'M56.6 158 L71.6 158 L72 163 C80 164.6 88.6 166.6 91.4 170.6 C92.4 172.4 91.4 175 88.6 175 L56 175 C54.6 170 55 163 56.6 158 Z',
          shoeDark,
        ) +
        rect(55, 173, 37, 3.4, '#14171C', r: 1.6) +
        line('M73 164.4 C76 163.6 79 164.6 81 166.4', '#454B55', 1.2);
  }
  return path(
        'M57.6 158 L70.6 158 C71.6 165 78.6 167.4 88.6 169.6 C91.4 170.4 91.6 173.6 89 174.4 L57 174.4 C55.6 170.6 56 165 57.6 158 Z',
        skinFill,
      ) +
      rect(54.6, 173.6, 39, 3.4, sandalBrown.base, r: 1.6) +
      line('M72.2 167 L80.6 172.6', sandalBrown.shade, 3.4) +
      line('M87 170.6 L87 173.4 M84 170 L84 173', skin.shade, 0.9);
}

String _torsoBack(Outfit outfit) {
  final c = _top(outfit);
  return path('M-14 2 C-25 6 -29.4 28 -28.4 56 C-28 76 -27.6 94 -25 108 L-6 108 L-6 4 Z', c.shade);
}

String _torso(Skin skin, Outfit outfit) {
  final b = StringBuffer();
  switch (outfit) {
    case Outfit.kurta:
      b
        ..write(
          path(
            'M-12 1 C-22.6 4.6 -26.6 26 -25.8 54 C-25.6 76 -25.6 94 -23 108.6 L47 110.6 C50.4 106 51.4 97.4 48.4 89.4 '
            'L23.4 85.4 C22.4 70 23.4 40 19.4 20 C16.4 10 12.6 4 8 1 Z',
            kurtaTeal.base,
          ),
        )
        ..write(
          path(
            'M-12 1 C-22.6 4.6 -26.6 26 -25.8 54 C-25.6 76 -25.6 94 -23 108.6 L-15 108.6 C-18 92 -19 70 -18.6 50 C-18.4 26 -14 8 -6 2.6 Z',
            kurtaTeal.shade,
          ),
        )
        ..write(line('M23.6 86 C34 87.4 42 88.6 48.4 89.4', kurtaTeal.shade, 1.6))
        ..write(line('M12.4 4.6 C15.6 12 17 20 17.4 28', kurtaTeal.shade, 1.6))
        ..write(circle(15.8, 13, 1.3, '#E8F1EE'))
        ..write(circle(17, 20.4, 1.3, '#E8F1EE'));
    case Outfit.salwar:
      b
        ..write(
          path(
            'M-11 1 C-20 5 -23.4 26 -22.8 50 C-22.6 74 -25 94 -23 108.6 L47 110.6 C50.4 106 51.4 97.4 48.4 89.4 '
            'L21.4 85.4 C19.4 74 20 62 22.4 50 C25.6 40 24.6 30 19 21 C15.4 13 12 5 8 1 Z',
            kurtaCoral.base,
          ),
        )
        ..write(
          path(
            'M-11 1 C-20 5 -23.4 26 -22.8 50 C-22.6 74 -25 94 -23 108.6 L-15 108.6 C-18 92 -17 70 -16 50 C-15.6 26 -12 8 -5 2.6 Z',
            kurtaCoral.shade,
          ),
        )
        ..write(line('M21.6 86 C33 87.4 42 88.6 48.4 89.4', kurtaCoral.shade, 1.6))
        ..write(line('M22 104.6 C32 105.6 42 106 49.6 105.6', dupattaGold.base, 2));
    case Outfit.coatSalwar || Outfit.coatTrousers:
      final inner = outfit == Outfit.coatSalwar ? salwarLavender : shirtBlue;
      b
        ..write(path('M-6 1 L9 1 C15 8 19 18 20 30 L21 84 L10 84 L4 10 Z', inner.base))
        ..write(
          path(
            'M-12 1 C-22.6 4.6 -26.6 26 -25.8 54 C-25.6 76 -25.6 94 -23 108.6 L44 110.6 C47 106 47.4 98 45 92 '
            'L22.6 86 C21.6 70 22.6 40 19.6 26 L12 40 L6 6 Z',
            coatWhite.base,
          ),
        )
        ..write(
          path(
            'M-12 1 C-22.6 4.6 -26.6 26 -25.8 54 C-25.6 76 -25.6 94 -23 108.6 L-15 108.6 C-18 92 -19 70 -18.6 50 C-18.4 26 -14 8 -6 2.6 Z',
            coatWhite.shade,
          ),
        )
        ..write(path('M6 6 L12 40 L19.6 26 C19 20 17 12 13 6 L9 2 Z', coatWhite.shade))
        ..write(line('M22.4 86 C30 88 38 90 45 92', coatWhite.shade, 1.6))
        ..write(rect(-6, 64, 14, 3, coatWhite.shade, r: 1.5));
  }
  return b.toString();
}

String _collar(Skin skin, Outfit outfit) {
  switch (outfit) {
    case Outfit.kurta:
      return path('M-12 1 C-6 -2 4 -2 9 1 L8.6 3.6 C3 1.4 -6 1.4 -11 4 Z', kurtaTeal.shade);
    case Outfit.salwar:
      return path('M-12 -0.6 C-5 2 3 3.4 9 2.4 C17 7.4 23.6 17 25.6 28.4 C14 31 -4 22 -13 11 Z', dupattaGold.base) +
          path('M-13 11 C-4 22 14 31 25.6 28.4 L24.8 24.4 C13 26 -2 18 -11.4 7.4 Z', dupattaGold.shade) +
          line('M-7 3 C0 11 10 17 21.6 18.4', dupattaGold.shade, 1.2);
    case Outfit.coatSalwar || Outfit.coatTrousers:
      return path('M-12 1 C-8 -1.6 -2 -2 2 -1.4 L8 14 L4 16 Z', coatWhite.shade, opacity: 0.8);
  }
}

const _armShape =
    'M-13.6 12 C-15 0 6 -2 8.6 12 L7.4 50 C16 58 30 66 41.6 73.6 L44.4 86.2 C30 80 12 72 -1.6 67.6 '
    'C-10 65.6 -13.4 59 -13.6 50 Z';

String _armOnKnee(Skin skin, Outfit outfit) {
  final c = _top(outfit);
  final b = StringBuffer()
    ..write(g(path(_armShape, c.shade), x: -2.6, y: 1.8))
    ..write(path(_armShape, skin.base));
  switch (outfit) {
    case Outfit.kurta || Outfit.salwar:
      b
        ..write(
          path(
            'M-13.6 12 C-15 0 6 -2 8.6 12 L7.4 50 C13 55 20 59.6 26.4 63.6 L22.4 76.4 C14 73 6 70 -1.6 67.6 '
            'C-10 65.6 -13.4 59 -13.6 50 Z',
            c.base,
          ),
        )
        ..write(path('M23.4 61.6 L28 64.6 L23.8 77.2 L19.2 75.4 Z', c.shade))
        ..write(line('M-6 20 C-6 34 -4 44 0 52', c.shade, 1.6));
    case Outfit.coatSalwar || Outfit.coatTrousers:
      final cuff = outfit == Outfit.coatSalwar ? salwarLavender : shirtBlue;
      b
        ..write(
          path(
            'M-13.6 12 C-15 0 6 -2 8.6 12 L7.4 50 C16 58 28 65.4 38.4 71.6 L40.8 84.6 C28 79.4 12 72 -1.6 67.6 '
            'C-10 65.6 -13.4 59 -13.6 50 Z',
            c.base,
          ),
        )
        ..write(path('M-1.6 67.6 C12 72 28 79.4 40.8 84.6 L40.4 82 C28 77 14 70.6 4 66.4 Z', c.shade))
        ..write(path('M36.4 70.4 L40.6 72.8 L42.8 85.4 L38.6 84 Z', cuff.base))
        ..write(line('M-6 20 C-6 34 -4 44 0 52', c.shade, 1.6));
  }
  b.write(_handOnKnee(skin));
  return b.toString();
}

String _handOnKnee(Skin skin) =>
    path(
      'M42.4 74.6 C48 70.6 57 71.6 63.2 76.8 C67.4 80.4 69.4 86 68 91.6 C67.4 94 64.6 94.2 64 91.6 '
      'C62.6 87.8 60 86.4 56 86.6 L44.6 87.4 Z',
      skin.base,
    ) +
    line('M58.6 79.4 C61.4 82 63.4 85.4 64.4 89.6 M54.4 80.6 C57.4 83 59 85.4 60.2 88.4', skin.shade, 1.1) +
    path('M45 80 C49 79 53 81 55 84.6 C52 86.4 47.6 86.6 44.6 86.4 Z', skin.shade, opacity: 0.6);

// ---------------------------------------------------------------- objects

/// A surgical mask over the mouth of a head drawn with [head] (same coordinates).
String mask() =>
    line('M14 -2 L-3.6 -6.6 M14 15 L-3 1.4', '#F4F8FC', 1.4) +
    path('M15.4 -1.8 C21 -3.6 28.6 -3.4 34.6 -0.8 C36.4 5 35.6 14 32 21 C26 24 19 23.6 15 20.6 C13.4 13 13.6 5 15.4 -1.8 Z', '#CFE2F3') +
    path('M15 12 C21 13.6 28 13.6 34.6 11.6 C34.2 15 33.4 18 32 21 C26 24 19 23.6 15 20.6 Z', '#B3CDE6') +
    line('M15.6 4 C22 5.4 29 5.4 35.4 3.6 M15.2 9 C22 10.6 29 10.6 35.2 8.6', '#9FBEDC', 1.1);

/// A phone seen from the front, lying sideways: the bottom (microphone) end is on the left.
String phoneSideways({double w = 104, double h = 46}) =>
    rect(0, 0, w, h, phoneBody, r: 10) +
    rect(9, 4.5, w - 18, h - 9, phoneScreen, r: 4) +
    rect(3, h / 2 - 5, 2.6, 10, '#3D4A5A', r: 1.3) +
    circle(w / 2 - 14, h / 2, 5.4, '#E06B5E') +
    line(
      'M${_n(w / 2 - 2)} ${_n(h / 2 - 7)} V${_n(h / 2 + 7)} M${_n(w / 2 + 6)} ${_n(h / 2 - 11)} V${_n(h / 2 + 11)} '
          'M${_n(w / 2 + 14)} ${_n(h / 2 - 5)} V${_n(h / 2 + 5)} M${_n(w / 2 + 22)} ${_n(h / 2 - 9)} V${_n(h / 2 + 9)} '
          'M${_n(w / 2 + 30)} ${_n(h / 2 - 3)} V${_n(h / 2 + 3)}',
      '#6E9FD0',
      3.4,
    );

/// A health worker's hand coming from the lower right and holding a [phoneSideways] whose
/// top-left corner is at (0, 0): the palm is behind the phone, the thumb lies along its lower
/// edge and the fingertips curl over its upper edge. The sleeve runs far off the picture.
String workerHandWithPhone(Skin skin) =>
    _besideUprightPhone(
      // Index finger, stretched behind the phone.
      path('M38 52 L46 43 C48.6 37 50.6 31.4 53.4 27.6 C55.4 24.8 59.6 25 61 28 C62.4 31.2 61.4 35 59.4 38.6 C56.4 44 51.6 50 46 55 Z', skin.shade) +
          path('M38 50 L46 41.4 C48.6 35.6 50.4 30.4 53 27 C55.2 24.4 59 24.8 60.2 27.6 C61.4 30.6 60.4 34 58.4 37.4 C55.4 42.6 51 48 46 52.4 Z', skin.base) +
          // Palm, heel of the hand and wrist.
          path('M4 46 L-6 60 C-14 72 -20 84 -23 97 C-26 106 -34 116 -42 124 L-8 142 C-3 134 1 129 7 124 C18 121.6 30 114 37 102 L40 60 Z', skin.base) +
          path('M37 102 C30 114 18 121.6 7 124 C1 129 -3 134 -8 142 L-14 139 C-9 131 -4 125 1.6 120 C12 118 22 112 28.6 102 Z', skin.shade),
    ) +
    phoneSideways() +
    _besideUprightPhone(
      // Thumb and the ball of the hand, over the edge of the phone.
      path('M-23 98 C-21.6 86 -21 74 -18.6 63 C-17 54.6 -12 48.6 -10 40.6 C-9 36 -7.6 32 -4 31.8 C0.6 31.6 2.6 37 2.2 43 '
              'C1.8 49.6 -0.4 54.6 -0.8 60 C-1.4 65 0.6 69 1.2 75 C2 84 0.6 94 -2.6 104 L-14 108 Z', skin.base) +
          path('M2.2 43 C1.8 49.6 -0.4 54.6 -0.8 60 C-1.4 65 0.6 69 1.2 75 C2 84 0.6 94 -2.6 104 C-3 94 -2.4 84 -3.6 75 '
              'C-4.4 69 -5 64 -4 58.6 C-3 53 -0.2 49 2.2 43 Z', skin.shade) +
          path('M-7.8 41.4 C-7.6 37 -6.6 33.4 -3.8 33.2 C-1.2 33.2 -0.6 36.6 -1.6 39.6 C-2.6 42.4 -5 43.4 -7.8 41.4 Z', _nail) +
          // Three fingertips.
          _fingertip(skin, 52, 58.4, 17, 12) +
          _fingertip(skin, 52.2, 73, 16.6, 11.8) +
          _fingertip(skin, 51.4, 86.2, 14.6, 10.4),
    ) +
    _besideUprightPhone(
      path('M-39 116 L-6 141 L-140 330 L-190 300 Z', coatWhite.base) +
          path('M-13 135.6 L-6 141 L-140 330 L-151 323 Z', coatWhite.shade) +
          path('M-37 111 C-36 109.6 -34.4 109.4 -33 110.4 L-3.4 132 C-2 133 -1.8 134.6 -2.8 136 L-8 143 L-42 118 Z', '#8FB8E0') +
          path('M-9 128 L-3.4 132 C-2 133 -1.8 134.6 -2.8 136 L-8 143 L-14.6 138 Z', '#76A3CF'),
    );

const _nail = '#EBC6AC';

/// Turns a drawing made around an upright phone (46 x 104) to fit a [phoneSideways].
String _besideUprightPhone(String svg) => g(svg, y: 46, rotate: -90);

/// The end of a finger curling over the right edge of an upright phone, nail to the left.
String _fingertip(Skin skin, double cx, double cy, double w, double h) => g(
  rect(-w / 2, -h / 2 + 1.5, w, h, skin.shade, r: h / 2) +
      rect(-w / 2, -h / 2, w, h, skin.base, r: h / 2) +
      path('M${_n(-w / 2 + 1.6)} ${_n(-h * 0.2)} C${_n(-w / 2 + 3)} ${_n(-h * 0.36)} ${_n(-w * 0.14)} ${_n(-h * 0.36)} ${_n(-w * 0.04)} ${_n(-h * 0.1)} '
          'C${_n(-w * 0.06)} ${_n(h * 0.16)} ${_n(-w * 0.22)} ${_n(h * 0.3)} ${_n(-w * 0.32)} ${_n(h * 0.24)} Z', _nail),
  x: cx,
  y: cy,
  rotate: -9,
);
