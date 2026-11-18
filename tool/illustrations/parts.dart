/// Drawing parts for the app's illustrations: one flat style, no outlines,
/// two-tone shading. People are drawn in side view, facing right, in "head
/// units" (a head is about 64 units tall). Mirror with [flip] to face left.
library;

part 'things.dart';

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
const skinDeep = Skin('#7E4C2C', '#663B20', '#45200F');

const hairBlack = HairColour('#1E1719', '#3C3236');
const hairGrey = HairColour('#8F8D92', '#B9B7BC');

const eyeDark = '#20140F';
const gold = '#D9A033';
const jasmine = '#FFFDF6';

const kurtaTeal = Cloth('#2E8B7E', '#226C62');
const pyjamaCream = Cloth('#ECE3CF', '#D2C6AC');
const sareeMaroon = Cloth('#A8344F', '#83243B');
const blouseGreen = Cloth('#2F6E52', '#24563F');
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

String circle(double cx, double cy, double r, String fill) =>
    '<circle cx="${_n(cx)}" cy="${_n(cy)}" r="${_n(r)}" fill="$fill"/>';

String ellipse(double cx, double cy, double rx, double ry, String fill, {double rotate = 0}) =>
    '<ellipse cx="${_n(cx)}" cy="${_n(cy)}" rx="${_n(rx)}" ry="${_n(ry)}" fill="$fill"'
    '${rotate != 0 ? ' transform="rotate(${_n(rotate)} ${_n(cx)} ${_n(cy)})"' : ''}/>';

String rect(double x, double y, double w, double h, String fill, {double r = 0}) =>
    '<rect x="${_n(x)}" y="${_n(y)}" width="${_n(w)}" height="${_n(h)}"${r > 0 ? ' rx="${_n(r)}"' : ''} fill="$fill"/>';

String _n(double v) {
  final s = v.toStringAsFixed(2);
  return s.contains('.') ? s.replaceFirst(RegExp(r'\.?0+$'), '') : s;
}

// ---------------------------------------------------------------- heads

enum HairStyle { short, bun, plait }

enum Face { neutral, smile, cough, shh }

/// A head facing right. Origin = middle of the skull; the neck ends at y = 36.
String head({
  required Skin skin,
  required HairColour hair,
  HairStyle style = HairStyle.short,
  Face face = Face.neutral,
  bool moustache = false,
  bool older = false,
  bool earrings = false,
  bool noseStud = false,
  bool flowers = false,
  bool glasses = false,
}) {
  final open = face == Face.cough;
  final b = StringBuffer()
    ..write(path('M-12.4 2 L11.4 10 L12.4 40 L-13.4 40 Z', skin.shade))
    ..write(_skull(skin, open))
    ..write(_ear(skin));
  if (earrings) {
    b
      ..write(circle(-4.5, 4.2, 1.7, gold))
      ..write(path('M-6 5.5 L-3 5.5 L-4.5 9.5 Z', gold));
  }
  b.write(_hair(style, hair, flowers));
  b.write(_eye(face, hair));
  if (older) {
    b
      ..write(line('M12.5 -7.5 L10 -6.2 M12.8 -5.6 L10.6 -4', skin.shade, 1))
      ..write(line('M25.5 2.5 Q22.5 6 24 10', skin.shade, 1.1));
  }
  b.write(line('M27.4 0.4 Q28.8 -1.2 30.6 0.6', skin.shade, 1.3));
  if (noseStud) b.write(circle(28.2, -0.6, 0.95, gold));
  switch (face) {
    case Face.neutral || Face.shh:
      b.write(line('M27.9 8.9 L24.6 9.4', skin.lip, 1.5));
    case Face.smile:
      b.write(line('M28 8.2 Q26.4 10.9 23.4 9.6', skin.lip, 1.5));
    case Face.cough:
      b.write(path('M28.6 6.4 C26 6.9 23.6 8.6 23.6 10.6 C23.6 12.8 25.6 13.8 27.8 13.6 Z', skin.lip));
  }
  if (moustache) {
    b.write(path(open ? 'M22.6 5.2 C25 3.4 29.2 3.4 30.4 4.8 C29.6 6.8 25.6 7 22.6 6.6 Z' : 'M22.4 5.4 C25 3.5 29.4 3.6 30.4 5 C29.6 7.2 25.4 7.6 22.4 7 Z', hair.base));
  }
  if (glasses) {
    b
      ..write(line('M15 -10.5 L-1.5 -8.5', '#2B2B2B', 1.4))
      ..write('<rect x="15" y="-14" width="10.5" height="8.5" rx="2.4" fill="#FFFFFF" fill-opacity="0.25" stroke="#2B2B2B" stroke-width="1.5"/>');
  }
  return b.toString();
}

String _skull(Skin skin, bool open) {
  const top = 'M-6 10 C-20 8 -27 -4 -25 -16 C-23 -32 -10 -40 4 -40 C18 -40 26 -30 26 -18 '
      'C26 -15 27 -13 28 -11 L33 -1.2 C34 1 32.4 3 29.4 3 L28.2 5';
  const closed = 'C29 6 29 7 28.2 8 C27.6 8.6 27.6 9.4 28.2 10 C28.2 12 27.2 13 26.2 14 '
      'C26 18 23 22 17 23 C10 24 2 18 -2 12 Z';
  const dropped = 'C29 5.6 29 6 28.6 6.4 L27.8 13.6 C28.2 15.2 27.2 16.6 26.2 17.6 '
      'C25.8 21.4 22.6 25.4 17 26 C10 26.6 2 19.6 -2 12 Z';
  return path('$top ${open ? dropped : closed}', skin.base) +
      path('M18 21 C12 22 5 17 1 11 C6 15 12 18 18 19.4 Z', skin.shade, opacity: 0.55);
}

String _ear(Skin skin) =>
    ellipse(-4, -3.5, 5.2, 7.6, skin.base) +
    path('M-2.6 -8.6 C-6.6 -9 -8 -3 -6.4 0.6 C-5.6 2.2 -4 2.4 -3.2 1.2 C-5 -0.6 -5 -5.6 -2.6 -8.6 Z', skin.shade);

String _eye(Face face, HairColour hair) {
  final b = StringBuffer();
  if (face == Face.cough) {
    b
      ..write(line('M15.4 -9.2 Q19.4 -6.8 23 -9.6', eyeDark, 1.7))
      ..write(line('M14.2 -13.4 Q19 -13.2 24.6 -15.6', hair.base, 2.4));
  } else {
    b
      ..write(path('M15.2 -9.4 Q19.4 -13.2 23.2 -9.8 Q19.6 -7.2 15.2 -9.4 Z', '#FFFFFF'))
      ..write(ellipse(20.2, -9.7, 1.95, 2.35, eyeDark))
      ..write(line('M14.8 -9.6 Q19.4 -13.8 23.6 -10.2', eyeDark, 1.5))
      ..write(line('M14 -15.4 Q19 -18 25 -15.8', hair.base, 2.4));
  }
  return b.toString();
}

String _hair(HairStyle style, HairColour hair, bool flowers) {
  switch (style) {
    case HairStyle.short:
      return path(
            'M25 -21.5 C22.6 -27 14.4 -28.4 9.2 -25.4 C5.2 -22.4 4.2 -14.4 4.2 -5.4 L1.2 -5.4 '
            'C0.6 -10.4 -1.8 -13.2 -5.6 -13.2 C-9 -13.2 -10.2 -8 -9.4 -2 C-8.6 3.6 -7.6 7.6 -6.4 10.8 '
            'C-16.8 10 -27.6 2 -27.4 -14.4 C-27.2 -32.4 -12.4 -44.2 6 -43.2 C18.4 -42.4 27.6 -34 25 -21.5 Z',
            hair.base,
          ) +
          path('M10 -40 C18 -45 28 -42 31 -34 C31.6 -30 30 -26.6 27.4 -24.6 C27 -30 22 -34.6 15.6 -35.4 Z', hair.base) +
          line('M14 -40 C20.6 -41.4 26.6 -38.6 28.8 -33.4', hair.light, 1.6) +
          line('M-19.5 -28 C-14 -36.5 -3 -40.5 8 -39.2', hair.light, 2.6) +
          line('M14.5 -37.6 C18.6 -36 21.6 -33.2 23 -29.6', hair.light, 2);
    case HairStyle.bun || HairStyle.plait:
      final b = StringBuffer()
        ..write(path(
          'M26.2 -20.4 C24.6 -28.6 14 -31.6 7.6 -28.2 C2.8 -24.4 1.8 -14.8 2.6 -6.6 L-0.4 -6.6 '
          'C-1 -11.2 -3 -13.4 -6 -13.4 C-9.4 -13.4 -10.4 -8 -9.6 -2 C-8.8 3.6 -7.6 7.6 -6.4 10.8 '
          'C-17 10 -28 2 -27.8 -14.6 C-27.6 -32.6 -12.6 -44.4 6 -43.4 C18.6 -42.6 28.6 -33.6 26.2 -20.4 Z',
          hair.base,
        ))
        ..write(line('M20.6 -32.6 C8 -34.6 -10 -28 -21.6 -12', hair.light, 1.6))
        ..write(line('M-20.4 -28.6 C-14.6 -37 -3.4 -41 8.4 -39.6', hair.light, 2.6));
      if (style == HairStyle.bun) {
        b
          ..write(circle(-27.4, -2.4, 10.4, hair.base))
          ..write(line('M-33.6 -7.4 C-30.6 -11 -24.6 -11.4 -21.4 -8', hair.light, 2))
          ..write(line('M-34.4 1.4 C-31.4 5.4 -25.4 6.4 -21 3.4', hair.light, 1.4));
        if (flowers) {
          for (final p in const <(double, double)>[(-36, -6), (-35.6, -1), (-34.2, 3.8), (-31.2, 7.6), (-27, 9.4), (-22.4, 9)]) {
            b.write(circle(p.$1, p.$2, 2.4, jasmine));
          }
          b.write(line('M-36 -6 C-37 2 -30 10 -22 9', '#E8E1C8', 0.8));
        }
      }
      return b.toString();
  }
}

/// A plait hanging down the back of a head placed with [head]. Draw it before the body.
String plait(HairColour hair) {
  final b = StringBuffer()..write(path('M-14 0 C-20 4 -24 8 -24 14 L-16 14 C-14 8 -12 4 -10 2 Z', hair.base));
  for (var i = 0; i < 7; i++) {
    final y = 16.0 + i * 8.6;
    final w = 6.0 - i * 0.35;
    b
      ..write(ellipse(-20 - i * 0.6, y, w, 5.6, hair.base, rotate: i.isEven ? -18 : 18))
      ..write(line('M${_n(-24 - i * 0.6)} ${_n(y - 1.4)} Q${_n(-20 - i * 0.6)} ${_n(y + 2.8)} ${_n(-16 - i * 0.6)} ${_n(y - 0.6)}', hair.light, 1));
  }
  b
    ..write(rect(-24.6, 74, 7, 4.4, '#B3261E', r: 1.6))
    ..write(path('M-24 78 L-17.6 78 L-19 86 L-21 87.6 L-22.6 86 Z', hair.base));
  return b.toString();
}

// ---------------------------------------------------------------- bodies

enum Outfit { kurta, saree, coatSalwar, coatTrousers }

/// Where [seatedPerson] puts the head; use it for things drawn on the head (e.g. [mask]).
const seatedHeadY = -31.0;

/// A person sitting on a chair, facing right. Origin = base of the neck.
/// Floor at y = 176.
String seatedPerson({
  required Skin skin,
  required String headSvg,
  required Outfit outfit,
  String? backHair,
  String? hands,
  bool chair = true,
  bool armOnKnee = true,
  String extrasFront = '',
}) {
  final b = StringBuffer();
  if (chair) b.write(_chairBack());
  if (backHair != null) b.write(backHair);
  b.write(_legs(skin, outfit, far: true));
  b.write(_torsoBack(outfit));
  b.write(_legs(skin, outfit, far: false));
  b.write(_torso(skin, outfit));
  if (chair) b.write(_chairSeat());
  b.write(g(headSvg, x: 2, y: seatedHeadY));
  b.write(_collar(skin, outfit));
  b.write(extrasFront);
  if (armOnKnee) b.write(_armOnKnee(skin, outfit));
  if (hands != null) b.write(hands);
  return b.toString();
}

Cloth _top(Outfit o) => switch (o) {
  Outfit.kurta => kurtaTeal,
  Outfit.saree => sareeMaroon,
  Outfit.coatSalwar || Outfit.coatTrousers => coatWhite,
};

Cloth _bottom(Outfit o) => switch (o) {
  Outfit.kurta => pyjamaCream,
  Outfit.saree => sareeMaroon,
  Outfit.coatSalwar => salwarLavender,
  Outfit.coatTrousers => trouserGrey,
};

String _chairBack() =>
    rect(-46, 14, 12, 98, chairNavy.base, r: 6) +
    rect(-46, 14, 5, 98, chairNavy.shade, r: 3) +
    rect(-42, 112, 5, 64, steelDark, r: 2);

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
  final sareeLong = outfit == Outfit.saree;
  b.write(g(
    path('M-22 84 L60 86.4 C70.4 86.6 75.6 92.6 75.6 99.4 C75.6 106.4 70.6 110.6 63.4 110.6 L-22 110.6 Z', colour) +
        path(
          sareeLong
              ? 'M53.6 98 L76 98 C78 120 80 150 82 170 L50.6 170 C52 146 53 120 53.6 98 Z'
              : 'M55.6 100 C52.4 118 53.6 140 57.4 160 L71 160 C71.8 140 74.6 118 74.4 100 Z',
          colour,
        ),
    x: dx,
  ));
  final footShade = far ? skin.shade : skin.base;
  b.write(g(_foot(skin, outfit, footShade), x: dx));
  if (!far && outfit != Outfit.saree) {
    b.write(line('M30 99 C42 101 52 101 62 99', cloth.shade, 2, opacity: 0.8));
  }
  if (sareeLong && !far) {
    b
      ..write(path('M50.6 164 L82 164 L82.4 170 L50.4 170 Z', gold))
      ..write(line('M62 104 C61 124 61 146 62 164 M70 104 C70.6 126 71.6 146 73 164', sareeMaroon.shade, 1.6));
  }
  return b.toString();
}

String _foot(Skin skin, Outfit outfit, String skinFill) {
  if (outfit == Outfit.coatSalwar || outfit == Outfit.coatTrousers) {
    return path('M56.6 158 L71.6 158 L72 163 C80 164.6 88.6 166.6 91.4 170.6 C92.4 172.4 91.4 175 88.6 175 L56 175 C54.6 170 55 163 56.6 158 Z', shoeDark) +
        rect(55, 173, 37, 3.4, '#14171C', r: 1.6) +
        line('M73 164.4 C76 163.6 79 164.6 81 166.4', '#454B55', 1.2);
  }
  final top = outfit == Outfit.saree ? 168.0 : 158.0;
  return path('M57.6 ${_n(top)} L70.6 ${_n(top)} C71.6 165 78.6 167.4 88.6 169.6 C91.4 170.4 91.6 173.6 89 174.4 L57 174.4 C55.6 170.6 56 165 57.6 ${_n(top)} Z', skinFill) +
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
        ..write(path('M-12 1 C-22.6 4.6 -26.6 26 -25.8 54 C-25.6 76 -25.6 94 -23 108.6 L47 110.6 C50.4 106 51.4 97.4 48.4 89.4 '
            'L23.4 85.4 C22.4 70 23.4 40 19.4 20 C16.4 10 12.6 4 8 1 Z', kurtaTeal.base))
        ..write(path('M-12 1 C-22.6 4.6 -26.6 26 -25.8 54 C-25.6 76 -25.6 94 -23 108.6 L-15 108.6 C-18 92 -19 70 -18.6 50 C-18.4 26 -14 8 -6 2.6 Z', kurtaTeal.shade))
        ..write(line('M23.6 86 C34 87.4 42 88.6 48.4 89.4', kurtaTeal.shade, 1.6))
        ..write(line('M12.4 4.6 C15.6 12 17 20 17.4 28', kurtaTeal.shade, 1.6))
        ..write(circle(15.8, 13, 1.3, '#E8F1EE'))
        ..write(circle(17, 20.4, 1.3, '#E8F1EE'));
    case Outfit.saree:
      b
        ..write(path('M-12 1 C-22.6 4.6 -26.6 26 -25.8 54 C-25.6 76 -25.6 94 -23 108.6 L48 110.6 C51.4 105 52 96 48.4 88.6 '
            'L23.4 84 C22.4 70 23.4 40 19.4 20 C16.4 10 12.6 4 8 1 Z', blouseGreen.base))
        ..write(path('M-25.8 62 C-25.6 80 -25.6 94 -23 108.6 L48 110.6 C51.4 105 52 96 48.4 88.6 L23.4 84 C23 76 22.6 68 22 62 Z', sareeMaroon.base))
        ..write(path('M10 1 C2 1 -8 2 -14 4 C-16 20 -20 48 -26 70 L-16 72 C-6 50 8 28 22 22 C20 12 16 4 10 1 Z', sareeMaroon.base))
        ..write(path('M-26 70 L-16 72 C-6 50 8 28 22 22 L22.6 26 C9 32 -4 52 -14 74 L-26.6 72 Z', gold))
        ..write(line('M-20 58 C-12 44 -2 34 8 28', sareeMaroon.shade, 1.4))
        ..write(line('M24 88 C34 90 42 91 48.4 90', sareeMaroon.shade, 1.6));
    case Outfit.coatSalwar || Outfit.coatTrousers:
      final inner = outfit == Outfit.coatSalwar ? salwarLavender : shirtBlue;
      b
        ..write(path('M-6 1 L9 1 C15 8 19 18 20 30 L21 84 L10 84 L4 10 Z', inner.base))
        ..write(path('M-12 1 C-22.6 4.6 -26.6 26 -25.8 54 C-25.6 76 -25.6 94 -23 108.6 L44 110.6 C47 106 47.4 98 45 92 '
            'L22.6 86 C21.6 70 22.6 40 19.6 26 L12 40 L6 6 Z', coatWhite.base))
        ..write(path('M-12 1 C-22.6 4.6 -26.6 26 -25.8 54 C-25.6 76 -25.6 94 -23 108.6 L-15 108.6 C-18 92 -19 70 -18.6 50 C-18.4 26 -14 8 -6 2.6 Z', coatWhite.shade))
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
    case Outfit.saree:
      return '';
    case Outfit.coatSalwar || Outfit.coatTrousers:
      return path('M-12 1 C-8 -1.6 -2 -2 2 -1.4 L8 14 L4 16 Z', coatWhite.shade, opacity: 0.8);
  }
}

const _armShape = 'M-13.6 12 C-15 0 6 -2 8.6 12 L7.4 50 C16 58 30 66 41.6 73.6 L44.4 86.2 C30 80 12 72 -1.6 67.6 '
    'C-10 65.6 -13.4 59 -13.6 50 Z';

String _armOnKnee(Skin skin, Outfit outfit) {
  final c = _top(outfit);
  final b = StringBuffer()
    ..write(g(path(_armShape, c.shade), x: -2.6, y: 1.8))
    ..write(path(_armShape, skin.base));
  switch (outfit) {
    case Outfit.saree:
      b
        ..write(path('M-13.6 12 C-15 0 6 -2 8.6 12 L8 30 C2 32 -8 32 -13.6 30 Z', blouseGreen.base))
        ..write(path('M-13.6 26 C-8 28.4 2 28.4 8.2 26 L8 30 C2 32 -8 32 -13.6 30 Z', blouseGreen.shade))
        ..write(path('M34.6 74.6 L38.6 76.6 L39.6 83.4 L35.2 81.4 Z', gold));
    case Outfit.kurta:
      b
        ..write(path('M-13.6 12 C-15 0 6 -2 8.6 12 L7.4 50 C13 55 20 59.6 26.4 63.6 L22.4 76.4 C14 73 6 70 -1.6 67.6 '
            'C-10 65.6 -13.4 59 -13.6 50 Z', c.base))
        ..write(path('M23.4 61.6 L28 64.6 L23.8 77.2 L19.2 75.4 Z', c.shade))
        ..write(line('M-6 20 C-6 34 -4 44 0 52', c.shade, 1.6));
    case Outfit.coatSalwar || Outfit.coatTrousers:
      final cuff = outfit == Outfit.coatSalwar ? salwarLavender : shirtBlue;
      b
        ..write(path('M-13.6 12 C-15 0 6 -2 8.6 12 L7.4 50 C16 58 28 65.4 38.4 71.6 L40.8 84.6 C28 79.4 12 72 -1.6 67.6 '
            'C-10 65.6 -13.4 59 -13.6 50 Z', c.base))
        ..write(path('M-1.6 67.6 C12 72 28 79.4 40.8 84.6 L40.4 82 C28 77 14 70.6 4 66.4 Z', c.shade))
        ..write(path('M36.4 70.4 L40.6 72.8 L42.8 85.4 L38.6 84 Z', cuff.base))
        ..write(line('M-6 20 C-6 34 -4 44 0 52', c.shade, 1.6));
  }
  b.write(_handOnKnee(skin));
  return b.toString();
}

String _handOnKnee(Skin skin) =>
    path('M42.4 74.6 C48 70.6 57 71.6 63.2 76.8 C67.4 80.4 69.4 86 68 91.6 C67.4 94 64.6 94.2 64 91.6 '
        'C62.6 87.8 60 86.4 56 86.6 L44.6 87.4 Z', skin.base) +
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
    line('M${_n(w / 2 - 2)} ${_n(h / 2 - 7)} V${_n(h / 2 + 7)} M${_n(w / 2 + 6)} ${_n(h / 2 - 11)} V${_n(h / 2 + 11)} '
        'M${_n(w / 2 + 14)} ${_n(h / 2 - 5)} V${_n(h / 2 + 5)} M${_n(w / 2 + 22)} ${_n(h / 2 - 9)} V${_n(h / 2 + 9)} '
        'M${_n(w / 2 + 30)} ${_n(h / 2 - 3)} V${_n(h / 2 + 3)}', '#6E9FD0', 3.4);

/// A health worker's hand coming from the right and holding a [phoneSideways]
/// whose top-left corner is at (0, 0). The white-coat sleeve runs off to the right.
String workerHandWithPhone(Skin skin) =>
    path('M100 -1 C108 -6 120 -4 126 4 L127 44 C121 52 110 54 100 48 Z', skin.base) +
    path('M104 46 C112 51 121 50 127 44 L127 48 C121 54 110 55 102 50 Z', skin.shade) +
    phoneSideways() +
    path('M94 2.4 C93.4 -3.6 99 -6.4 104 -3.6 L106.4 2.4 Z', skin.base) +
    line('M98.6 -2 C100.8 -1.6 102.4 -0.4 103.2 1.4', skin.shade, 1) +
    path('M95 44 C95.4 50 101 52.4 106 49.4 L106.4 44 Z', skin.shade) +
    path('M112 42 C104 40.6 96 35 90 27.6 C87.6 24.4 89.6 20 93.6 21.4 C98 23 103 28 111.4 32 Z', skin.base) +
    ellipse(91.8, 24, 2.3, 3.1, '#E5BC9F', rotate: -50) +
    line('M100.4 35.4 C102.4 34.4 104 32.8 104.8 30.8', skin.shade, 1.1) +
    path('M123 1 L222 -2 L222 52 L123 49 Z', coatWhite.base) +
    path('M123 40 L222 43 L222 52 L123 49 Z', coatWhite.shade) +
    path('M118 0.6 L128 0.2 L128 49.4 L118 49 Z', '#8FB8E0') +
    path('M118 42 L128 42.4 L128 49.4 L118 49 Z', '#76A3CF');

/// Bust (head and shoulders) for close-ups, in head units. Origin = middle of the skull.
String bust({required Skin skin, required String headSvg, required Outfit outfit, String extras = ''}) {
  final top = _top(outfit);
  final b = StringBuffer()
    ..write(path('M-50 128 C-52 70 -40 36 -12.4 27 C0 29.6 8 33.6 14 37.4 C36 44 50 70 50 128 Z', top.base))
    ..write(path('M-50 128 C-52 70 -40 36 -12.4 27 L-5 29 C-24 44 -32 80 -30 128 Z', top.shade));
  b.write(headSvg);
  final details = switch (outfit) {
    Outfit.kurta =>
      path('M-12.4 31 C0 33.6 8 37.6 14 41.4 L14.4 45.4 C8 41.4 0 37.4 -12.4 35 Z', top.shade) +
          line('M14 40 C16 48 17 56 17.4 66', top.shade, 1.8) +
          circle(16.2, 50, 1.6, '#E8F1EE') +
          circle(17, 60, 1.6, '#E8F1EE'),
    Outfit.saree =>
      path('M10 36 C2 36 -8 37 -14 39 C-18 58 -24 84 -30 128 L-16 128 C-8 90 6 66 26 58 C22 48 16 40 10 36 Z', sareeMaroon.base) +
          path('M-30 128 L-16 128 C-8 90 6 66 26 58 L27.6 63 C10 70 -2 92 -10 128 Z', gold),
    Outfit.coatSalwar || Outfit.coatTrousers =>
      path('M-6 36 L10 36 C16 44 20 54 22 68 L12 128 L2 128 Z', salwarLavender.base) +
          path('M-10 36 L-4 36 L6 128 L-20 128 Z', coatWhite.shade, opacity: 0.6),
  };
  b
    ..write(g(details, y: -4))
    ..write(extras);
  return b.toString();
}

/// A raised hand with the index finger on the lips ("please stay quiet"), for [bust].
String shhHand(Skin skin, Cloth sleeve) =>
    path('M10 120 C14 100 20 70 26 46 L40 50 C36 72 30 100 28 120 Z', skin.base) +
    path('M10 120 C14 104 18 88 22 74 L34 78 C32 92 30 106 28 120 Z', sleeve.base) +
    path('M24 50 C22 40 26 32 34 31 C40 31 44 36 43 44 C42 50 38 54 32 54 C28 54 25 53 24 50 Z', skin.base) +
    path('M30.6 32 C30 22 30.4 12 31.6 6 C32.2 3.4 35.8 3.4 36 6 C36.6 12 36.6 22 35.8 33 Z', skin.base) +
    line('M36 38 C38.6 38.6 40.6 40.4 41.6 43 M35 44 C37.4 44.6 39.4 46.2 40.4 48.6', skin.shade, 1.1) +
    line('M31.4 8.6 C32.6 8 34.4 8 35.4 8.8', skin.shade, 0.9);
