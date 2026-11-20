part of 'parts.dart';

// ---------------------------------------------------------------- more people

enum StandingArm { down, wave, phone }

/// A health worker standing, facing right, in a white coat. Origin = base of
/// the neck; floor at y = 250.
String standingWorker({
  required Skin skin,
  required String headSvg,
  required Outfit outfit,
  String? backHair,
  StandingArm arm = StandingArm.down,
  bool stethoscope = false,
}) {
  final legs = _bottom(outfit);
  final inner = outfit == Outfit.coatSalwar ? salwarLavender : shirtBlue;
  final b = StringBuffer();
  if (backHair != null) b.write(backHair);
  b
    ..write(path('M-16 100 L4 100 L1 236 L-13 236 Z', legs.shade))
    ..write(g(_shoe(), x: -14))
    ..write(path('M-6 100 L14 100 C14 150 12 200 10 236 L-4 236 C-6 200 -7 150 -6 100 Z', legs.base))
    ..write(_shoe())
    ..write(path('M-14 2 C-25 6 -29.4 28 -28.4 56 C-28 90 -26 140 -24 172 L-10 172 L-6 4 Z', coatWhite.shade))
    ..write(path('M-6 1 L9 1 C15 8 19 18 20 30 L21 96 L8 96 L4 10 Z', inner.base))
    ..write(path('M-12 1 C-22.6 4.6 -26.6 26 -25.8 54 C-25.4 90 -23.6 140 -22 172 L22 172 C22 140 22.4 100 22.6 80 '
        'C22.6 60 21.6 40 19.6 26 L12 40 L6 6 Z', coatWhite.base))
    ..write(path('M-12 1 C-22.6 4.6 -26.6 26 -25.8 54 C-25.4 90 -23.6 140 -22 172 L-14 172 C-16 130 -18.4 90 -18.6 50 '
        'C-18.4 26 -14 8 -6 2.6 Z', coatWhite.shade))
    ..write(path('M6 6 L12 40 L19.6 26 C19 20 17 12 13 6 L9 2 Z', coatWhite.shade))
    ..write(rect(6, 112, 14, 3, coatWhite.shade, r: 1.5))
    ..write(g(headSvg, x: 2, y: seatedHeadY))
    ..write(path('M-12 1 C-8 -1.6 -2 -2 2 -1.4 L8 14 L4 16 Z', coatWhite.shade, opacity: 0.8))
    ..write(idBadge());
  if (stethoscope) b.write(_stethoscope());
  b.write(switch (arm) {
    StandingArm.down => _armDown(skin),
    StandingArm.wave => _armWave(skin),
    StandingArm.phone => _armPhone(skin),
  });
  return b.toString();
}

/// ID card on a lanyard, for a worker drawn with the neck base at (0, 0).
String idBadge() =>
    line('M0 2 L10 50 M9 2 L13 50', '#0B4F8A', 1.6) +
    rect(5, 49, 14, 19, '#FFFFFF', r: 2) +
    rect(5, 49, 14, 5, '#0B4F8A', r: 2) +
    circle(12, 59, 2.8, '#9DB8D3') +
    rect(8.4, 63.6, 7.2, 1.8, '#9DB8D3', r: 0.9);

String _stethoscope() =>
    line('M-9 3 C-12 22 -6 36 4 40 C12 42 17 34 17 24', '#4A5868', 2.4) +
    line('M9 2 C14 8 17 16 17 24', '#4A5868', 2.4) +
    circle(4.4, 41.6, 3.8, '#AEB9C5') +
    circle(4.4, 41.6, 1.7, '#7B8794');

String _shoe() =>
    path('M-4 230 L10 230 L11 237 C18 238 26 240.6 29 244.6 C30 246.6 29 249.6 26 249.6 L-5 249.6 C-6 244 -6 237 -4 230 Z', shoeDark) +
    rect(-6, 248, 36, 3.4, '#14171C', r: 1.6);

String _armDown(Skin skin) {
  const shape = 'M-13 12 C-14 0 6 -2 8.6 12 L10 92 C10 98 -2 99 -3 92 L-12 50 Z';
  return g(path(shape, coatWhite.shade), x: -2.4, y: 1.6) +
      path(shape, coatWhite.base) +
      path('M-3 89 L10 89 L10 94 L-2.6 94 Z', coatWhite.shade) +
      path('M-2.4 93 C-4 100 -3 110 2 114 C6 116 10 112 10.6 106 L10.4 93 Z', skin.base) +
      line('M3 104 L4 111 M6.6 103 L7.4 110', skin.shade, 1);
}

String _armWave(Skin skin) {
  const upper = 'M-13 12 C-14 0 6 -2 8.6 12 L40 26 C40 34 32 38 28 34 Z';
  const fore = 'M28 34 C26 26 36 22 40 28 L62 -6 C58 -12 50 -12 48 -6 Z';
  return g(path(upper, coatWhite.shade), x: -2.4, y: 1.6) +
      path(upper, coatWhite.base) +
      path(fore, coatWhite.base) +
      line('M30 30 C33 28 36 28 38 30', coatWhite.shade, 1.6) +
      path('M48 -6 C51 -10 59 -10 62 -6 L60.6 -2 C57 -5 52 -5 47.4 -2 Z', '#8FB8E0') +
      g(_openPalm(skin), x: 55, y: -7, rotate: 22);
}

/// An open palm facing the viewer, fingers up, wrist at (0, 0).
String _openPalm(Skin skin) =>
    path('M-8 0 C-9 -8 -9 -16 -7.4 -22 L7.6 -22 C9 -16 9 -8 8 0 Z', skin.base) +
    path('M-7.6 -20 C-8.4 -26 -8.6 -32 -7.6 -36 C-6.8 -38.4 -3.6 -38.4 -3.4 -36 L-3.4 -20 Z', skin.base) +
    path('M-3.6 -20 C-4 -28 -3.8 -36 -2.8 -40.4 C-2 -43 1.4 -43 1.6 -40.4 L1.4 -20 Z', skin.base) +
    path('M1.2 -20 C1 -28 1.4 -35.6 2.4 -39.4 C3.2 -41.8 6.4 -41.6 6.6 -39 L6.2 -20 Z', skin.base) +
    path('M5.8 -18 C6 -24 6.6 -29.6 7.8 -32.4 C8.8 -34.4 11.6 -34 11.6 -31.4 L9.6 -16 Z', skin.base) +
    path('M-7.6 -10 C-11 -12 -14.6 -16 -15.6 -20 C-16.2 -22.4 -13.8 -24 -12 -22.4 C-10 -20.4 -8 -18 -6.4 -16.6 Z', skin.base) +
    line('M-3.4 -21 L-3.4 -30 M1.4 -21 L1.4 -32 M6 -20 L6.4 -28', skin.shade, 0.9) +
    path('M-6 -6 C-2 -4 3 -4 6 -6 C4 -2 -2 -1.6 -6 -6 Z', skin.shade, opacity: 0.6);

String _armPhone(Skin skin) {
  const upper = 'M-13 12 C-14 0 6 -2 8.6 12 L8 58 C4 64 -6 64 -8 58 Z';
  const fore = 'M-8 58 C-8 50 4 48 8 54 L34 46 L36 60 Z';
  return g(path(upper, coatWhite.shade), x: -2.4, y: 1.6) +
      path(upper, coatWhite.base) +
      path(fore, coatWhite.base) +
      path('M31 45.4 L37 44 L38.4 59 L33.4 60 Z', '#8FB8E0') +
      g(rect(-6, -32, 18, 34, phoneBody, r: 4) + rect(-4, -29, 14, 28, '#3A4757', r: 2), x: 44, y: 50, rotate: 18) +
      path('M34 46 C38 42 46 42 48 48 C49 54 46 60 40 61 L36 60 Z', skin.base) +
      path('M40 47 C42 43 47 42 49 44 L48 50 Z', skin.base) +
      line('M42 52 L47 51 M42 56 L46.6 55', skin.shade, 1);
}

/// Seated arms holding a phone at the lap, screen toward the face. Use as
/// `hands` with `armOnKnee: false`.
String seatedArmsPhone(Skin skin, Outfit outfit) {
  final c = _top(outfit);
  const upper = 'M-13.6 12 C-15 0 6 -2 8.6 12 L8 56 C4 62 -6 62 -9 56 Z';
  const fore = 'M-9 56 C-8 48 4 46 8 52 L38 60 L35 74 Z';
  final cuff = outfit == Outfit.coatSalwar ? salwarLavender : shirtBlue;
  return g(rect(-5, -30, 18, 34, phoneBody, r: 4) + rect(-3, -27, 14, 28, '#3A4757', r: 2), x: 46, y: 62, rotate: 28) +
      g(path(upper, c.shade), x: -2.4, y: 1.6) +
      path(upper, c.base) +
      path(fore, c.base) +
      line('M-4 58 C6 60 20 64 34 70', c.shade, 1.6) +
      path('M32 58.4 L38.6 60.4 L35.6 74.6 L29.6 72.6 Z', cuff.base) +
      path('M36 60 C42 56 50 58 52 64 C53 70 48 75 42 75 L35 74 Z', skin.base) +
      path('M44 58.6 C46 55 51 55 52.6 58 L51 63 Z', skin.base) +
      line('M43 66 L49.4 64.4 M42.6 70 L48.6 69', skin.shade, 1);
}

// ---------------------------------------------------------------- things

/// A pedestal fan without its blades (see [fanBlades]); hub at (0, 0).
String fanBody() =>
    rect(-3.4, 16, 6.8, 52, steelDark, r: 3) +
    ellipse(0, 70, 22, 6, steelDark) +
    ellipse(0, 68, 20, 5, steel) +
    path('M-10 6 C-10 14 10 14 10 6 L8 18 L-8 18 Z', '#5D6B7A') +
    circle(0, 0, 33, '#C5D2DF') +
    circle(0, 0, 29, '#F6F9FC');

/// Fan blades around a hub at (0, 0); the app rotates this layer around the hub.
String fanBlades() {
  final blade = ellipse(0, -14, 8, 15, '#7C9CBC');
  return blade + g(blade, rotate: 120) + g(blade, rotate: 240) + circle(0, 0, 6, '#4A5868') + circle(0, 0, 2.6, steel);
}

/// The fan's front grille, drawn over the blades.
String fanGrille() {
  final b = StringBuffer();
  for (var i = 0; i < 8; i++) {
    b.write(g(line('M0 -7 L0 -29', '#C5D2DF', 1.2), rotate: i * 45.0));
  }
  b.write('<circle cx="0" cy="0" r="18" fill="none" stroke="#C5D2DF" stroke-width="1.2"/>');
  return b.toString();
}

/// A small flat TV on a stand; centre of the screen at (0, 0).
String tv() =>
    rect(-30, -21, 60, 40, '#2B3442', r: 4) +
    rect(-26, -17, 52, 32, '#6E9FD0', r: 2) +
    path('M-26 8 L-12 -4 L-2 6 L8 -2 L26 12 L26 15 L-26 15 Z', '#4F7FB0') +
    circle(14, -8, 4, '#F4D27A') +
    rect(-3, 19, 6, 9, '#4A5868') +
    rect(-14, 27, 28, 3.6, '#4A5868', r: 1.8);

/// A speech bubble with three dots; centre at (0, 0).
String speechBubble(String fill, {bool tailRight = false}) =>
    rect(-17, -11, 34, 22, fill, r: 9) +
    path(tailRight ? 'M8 10 L14 18 L2 10 Z' : 'M-8 10 L-14 18 L-2 10 Z', fill) +
    circle(-7, 0, 2.2, '#FFFFFF') +
    circle(0, 0, 2.2, '#FFFFFF') +
    circle(7, 0, 2.2, '#FFFFFF');

/// A chest X-ray film (front view); top-left at (0, 0), [w] x [h].
String xrayFilm({double w = 80, double h = 96}) => rect(0, 0, w, h, '#1C2430', r: 3) +
    g(
      path('M38 14 C30 14 22 22 16 36 C10 52 10 72 14 84 C22 88 32 86 36 80 C38 60 38 32 38 14 Z', '#6D7F93') +
          path('M42 14 C50 14 58 22 64 36 C70 52 70 72 66 84 C58 88 48 86 44 80 C42 60 42 32 42 14 Z', '#6D7F93') +
          rect(37.6, 8, 4.8, 80, '#C9D3DE', r: 2.4) +
          line('M37 26 C28 26 20 30 15 38 M37 36 C28 36 19 41 13.6 50 M37 46 C28 46 19 52 13 61 M37 56 C29 56 20 62 14 71 '
              'M43 26 C52 26 60 30 65 38 M43 36 C52 36 61 41 66.4 50 M43 46 C52 46 61 52 67 61 M43 56 C51 56 60 62 66 71',
              '#D7E0EA', 2.2, opacity: 0.85) +
          path('M30 68 C34 62 44 60 50 66 C52 74 46 80 38 80 C32 80 28 76 30 68 Z', '#A9B7C6', opacity: 0.8) +
          line('M14 10 C22 6 30 8 36 12 M66 10 C58 6 50 8 44 12', '#D7E0EA', 2.4),
      s: w / 80,
    );

/// A wall light box (X-ray viewer) with a film on it; top-left at (0, 0), 150 x 126.
String lightBox() =>
    rect(0, 0, 150, 126, '#B8C6D4', r: 8) +
    rect(7, 7, 136, 104, '#F7FBFF', r: 4) +
    g(xrayFilm(w: 76, h: 92), x: 37, y: 13) +
    rect(64, 4, 22, 9, steelDark, r: 2) +
    rect(10, 114, 130, 6, steel, r: 3) +
    circle(130, 117, 2.4, '#7FD39A');

/// A clipboard with a paper form; top-left at (0, 0), 128 x 168. The study-ID box
/// is at (22, 40)–(106, 66).
String clipboard() {
  final b = StringBuffer()
    ..write(rect(0, 0, 128, 168, '#B07D4F', r: 8))
    ..write(rect(10, 12, 108, 148, '#FFFFFF', r: 3))
    ..write(rect(40, -6, 48, 16, steel, r: 4))
    ..write(rect(50, -10, 28, 8, steelDark, r: 3))
    ..write(rect(20, 24, 56, 5, '#C9D6E3', r: 2.5))
    ..write('<rect x="22" y="40" width="84" height="26" rx="4" fill="#EAF2FA" stroke="#0B4F8A" stroke-width="2"/>');
  for (var i = 0; i < 4; i++) {
    final y = 82.0 + i * 18;
    b
      ..write('<rect x="20" y="${_n(y)}" width="12" height="12" rx="2" fill="#FFFFFF" stroke="#C9D6E3" stroke-width="1.6"/>')
      ..write(rect(40, y + 3.6, 64 - i * 8.0, 4.6, '#DCE5EE', r: 2.3));
  }
  return b.toString();
}

/// Handwriting in the study-ID box of [clipboard]: a scribble, not real letters.
String handwriting() =>
    line('M30 54 c3 -9 7 -9 8 0 s5 8 8 0 s5 -9 8 0 s5 8 8 0 s5 -9 8 0 s5 8 8 0 s5 -8 8 0', '#0B4F8A', 2.4);

/// A right hand writing with a pen, nib at (0, 0); the arm comes from the bottom right in a white coat.
String penHand(Skin skin) =>
    path('M58 -16 L160 24 L160 100 L64 24 Z', coatWhite.base) +
    path('M64 24 L160 100 L160 112 L62 30 Z', coatWhite.shade) +
    path('M47 -12 L60 -17 L68 20 L54 24 Z', '#8FB8E0') +
    path('M1 -16 C-1 -23 5 -27 10 -23 L15 -18 C11 -14 6 -12 1 -16 Z', skin.shade) +
    g(rect(-3.5, -50, 7, 50, '#0B4F8A', r: 3.5) + rect(-3.5, -50, 7, 10, '#083B68', r: 3) + path('M-3.5 -1 L3.5 -1 L0 7 Z', '#E8D7B8') +
        path('M-0.9 4.4 L0.9 4.4 L0 7 Z', eyeDark), y: -7, rotate: 28) +
    path('M5 -5 C9 -13 15 -21 24 -25 C35 -30 47 -22 51 -8 L57 14 L31 23 C22 21 12 16 8 9 C4 5 2 -1 5 -5 Z', skin.base) +
    ellipse(7.4, -6.6, 2.2, 3, '#E5BC9F', rotate: 30) +
    line('M8 -2.6 C14 -11 21 -17 29 -19.6', skin.shade, 1.2) +
    line('M12 8 C18 6 22 8 24 12 M17 14.6 C23 12.6 27 14.6 29 18.6', skin.shade, 1.2) +
    path('M40 -10 C46 -4 50 6 52 16 L57 14 L51 -8 C49 -14 45 -18 40 -20 Z', skin.shade, opacity: 0.55);

/// A phone seen from the front, upright; top-left at (0, 0), 70 x 130.
String phoneUpright({String screen = phoneScreen}) =>
    rect(0, 0, 70, 130, phoneBody, r: 12) + rect(5, 10, 60, 108, screen, r: 5) + rect(27, 4, 16, 3, '#3D4A5A', r: 1.5);

/// The phone showing a study ID: big blocks stand for the ID (no real text).
String phoneShowingId() =>
    phoneUpright() +
    rect(12, 22, 30, 5, '#9DB8D3', r: 2.5) +
    rect(10, 38, 50, 32, '#FFFFFF', r: 6) +
    rect(16, 47, 10, 14, '#0B4F8A', r: 2) +
    rect(30, 47, 10, 14, '#0B4F8A', r: 2) +
    rect(44, 47, 10, 14, '#0B4F8A', r: 2) +
    circle(35, 94, 11, '#1B6E34') +
    line('M29.6 94 L33.6 98 L41 89.6', '#FFFFFF', 2.8);

/// The phone's file picker: four files, the third an X-ray, highlighted.
String phoneFileList() {
  final b = StringBuffer(phoneUpright(screen: '#FFFFFF'))
    ..write(rect(10, 16, 34, 6, '#9DB8D3', r: 3))
    ..write(rect(49, 15, 11, 8, '#E3EEF8', r: 3));
  for (var i = 0; i < 4; i++) {
    final y = 30.0 + i * 21;
    final chosen = i == 2;
    if (chosen) b.write(rect(7, y - 2.4, 56, 21, '#D5E6F7', r: 4));
    b
      ..write(chosen ? g(xrayFilm(w: 14, h: 16), x: 11, y: y) : rect(11, y, 14, 16, i.isEven ? '#C8D9C4' : '#F2D9B8', r: 2))
      ..write(rect(30, y + 3, 26, 4, chosen ? '#0B4F8A' : '#C9D6E3', r: 2))
      ..write(rect(30, y + 10, 16, 3, '#DCE5EE', r: 1.5));
  }
  return b.toString();
}

/// A pointing hand (index finger up, tip at (0, 0)) with a white-coat sleeve below.
String pointingHand(Skin skin) =>
    path('M-16 44 L16 44 L26 130 L-26 130 Z', coatWhite.base) +
    path('M-16 44 L-6 44 L-12 130 L-26 130 Z', coatWhite.shade) +
    path('M-17 36 L17 36 L17 46 L-17 46 Z', '#8FB8E0') +
    path('M-4.4 2 C-4.4 -2.4 4.4 -2.4 4.4 2 L5 20 C10 17 17 19 18 25 C19.6 23 24 24 24 29 L22 38 L-16 38 '
        'C-19 32 -19 24 -13 20 C-11 18.6 -7.6 18.6 -5 20.4 Z', skin.base) +
    ellipse(0, 3, 2.4, 3, '#E5BC9F') +
    line('M5 21 L5.4 32 M11.6 21 L12 32 M18 26 L18 33 M-5 21 C-9 21 -12 23 -12 27', skin.shade, 1.1);

/// Two hands holding a phone sideways, screen toward the viewer; the screen
/// shows [screenContent] in a 120 x 76 box. Phone top-left at (0, 0), 148 x 96.
String phoneInTwoHands(Skin skin, String screenContent) =>
    path('M-34 66 L-6 54 L6 130 L-44 140 Z', coatWhite.base) +
    path('M182 66 L154 54 L142 130 L192 140 Z', coatWhite.base) +
    path('M-36 66 L-6 54 L-3 63 L-33 75 Z', '#8FB8E0') +
    path('M184 66 L154 54 L151 63 L181 75 Z', '#8FB8E0') +
    path('M-16 22 C-10 14 4 14 10 22 L12 64 C4 70 -10 70 -16 62 Z', skin.base) +
    path('M164 22 C158 14 144 14 138 22 L136 64 C144 70 158 70 164 62 Z', skin.base) +
    rect(0, 0, 148, 96, phoneBody, r: 12) +
    rect(14, 10, 120, 76, '#0E1520', r: 4) +
    g(screenContent, x: 14, y: 10) +
    path('M2 54 C0 48 4 42 10 44 L22 52 C24 58 20 62 14 60 Z', skin.base) +
    path('M146 54 C148 48 144 42 138 44 L126 52 C124 58 128 62 134 60 Z', skin.base) +
    ellipse(19.4, 54.4, 2.4, 2.8, '#E5BC9F') +
    ellipse(128.6, 54.4, 2.4, 2.8, '#E5BC9F');

/// Camera frame corners inside a 120 x 76 screen.
String frameCorners() => line('M30 6 H20 V16 M90 6 H100 V16 M30 70 H20 V60 M90 70 H100 V60', '#F4B740', 3);

// ---------------------------------------------------------------- small layers

String tickBadge({double r = 18}) =>
    circle(0, 0, r, '#1B6E34') +
    line('M${_n(-r * 0.45)} 0 L${_n(-r * 0.1)} ${_n(r * 0.35)} L${_n(r * 0.5)} ${_n(-r * 0.32)}', '#FFFFFF', r * 0.2);

String slash(double r) => line('M${_n(-r * 0.7)} ${_n(-r * 0.7)} L${_n(r * 0.7)} ${_n(r * 0.7)}', '#B3261E', 6);

String coughArcs() =>
    line('M0 -8 Q6 0 0 8', '#0B4F8A', 3.4) +
    line('M10 -16 Q20 0 10 16', '#0B4F8A', 3.4) +
    line('M20 -24 Q34 0 20 24', '#0B4F8A', 3.4);

String ring(double r) => '<circle cx="0" cy="0" r="${_n(r)}" fill="none" stroke="#F4B740" stroke-width="2.6"/>';

String measure(double length) =>
    line([for (var x = 8.0; x < length - 10; x += 10) 'M${_n(x)} 0 h5'].join(' '), '#0B4F8A', 2.6) +
    line('M0 -9 V9 M${_n(length)} -9 V9', '#0B4F8A', 2.6) +
    line('M9 -6 L2 0 L9 6 M${_n(length - 9)} -6 L${_n(length - 2)} 0 L${_n(length - 9)} 6', '#0B4F8A', 2.6);

String arrow(double length, {bool left = false}) => left
    ? line('M${_n(length)} 0 H4 M14 -10 L2 0 L14 10', '#0B4F8A', 4)
    : line('M0 0 H${_n(length - 4)} M${_n(length - 14)} -10 L${_n(length - 2)} 0 L${_n(length - 14)} 10', '#0B4F8A', 4);

String dot(String fill) => circle(0, 0, 8, fill);

String disc(double r) => '<circle cx="0" cy="0" r="${_n(r)}" fill="#FFFFFF" stroke="#C9D6E3" stroke-width="2"/>';

// ---------------------------------------------------------------- empty states and permissions

/// A clipboard whose four boxes are all ticked, with a pen beside it.
String clipboardAllDone() {
  final b = StringBuffer(clipboard());
  for (var i = 0; i < 4; i++) {
    final y = 82.0 + i * 18;
    b.write(line('M22.6 ${_n(y + 6)} L25.6 ${_n(y + 9)} L30 ${_n(y + 3)}', '#1B6E34', 2.2));
  }
  return b.toString();
}

/// An open, empty folder with a magnifying glass in front.
String emptyFolder() =>
    path('M10 30 C10 24 14 20 20 20 L62 20 L74 32 L150 32 C156 32 160 36 160 42 L160 120 L10 120 Z', '#D9A441') +
    rect(18, 38, 134, 70, '#FFFFFF', r: 4) +
    rect(26, 48, 70, 5, '#DCE5EE', r: 2.5) +
    path('M4 56 C4 50 8 46 14 46 L168 46 C174 46 176 50 175 56 L166 124 C165 128 162 130 158 130 L14 130 C10 130 7 128 7 124 Z', '#F0C05A') +
    path('M7 110 L175 110 L172 124 C171 128 168 130 164 130 L14 130 C10 130 7 128 7 124 Z', '#D9A441') +
    g(
      '<circle cx="0" cy="0" r="24" fill="#EAF2FA" fill-opacity="0.7" stroke="#4A5868" stroke-width="7"/>'
      '${line('M17 17 L40 40', '#4A5868', 10)}',
      x: 130,
      y: 78,
    );

/// A rack of three test tubes.
String tubeRack() {
  final b = StringBuffer();
  for (var i = 0; i < 3; i++) {
    final x = 22.0 + i * 40;
    b
      ..write(rect(x, 0, 22, 96, '#F6F9FC', r: 11))
      ..write('<rect x="${_n(x)}" y="0" width="22" height="96" rx="11" fill="none" stroke="#9FB3C8" stroke-width="3"/>')
      ..write(path('M${_n(x + 1.5)} 56 H${_n(x + 20.5)} V85 A9.5 9.5 0 0 1 ${_n(x + 1.5)} 85 Z', ['#E7B7C4', '#F2D9B8', '#C8D9C4'][i]))
      ..write(rect(x - 3, -6, 28, 10, ['#B3261E', '#0B4F8A', '#1B6E34'][i], r: 3));
  }
  b
    ..write(rect(0, 40, 150, 12, '#8D9BAA', r: 4))
    ..write(rect(0, 100, 150, 14, '#6F7D8C', r: 4))
    ..write(rect(6, 52, 8, 48, '#8D9BAA'))
    ..write(rect(136, 52, 8, 48, '#8D9BAA'));
  return b.toString();
}

/// An empty cardboard box with its flaps open.
String emptyBox() =>
    path('M0 40 L60 20 L150 30 L90 52 Z', '#E2B47A') +
    path('M0 40 L90 52 L90 132 L0 116 Z', '#C98F55') +
    path('M90 52 L150 30 L150 112 L90 132 Z', '#B27A43') +
    path('M10 44 L60 26 L140 34 L90 48 Z', '#8E5E2E', opacity: 0.55) +
    path('M0 40 L-22 18 L40 -2 L60 20 Z', '#E2B47A') +
    path('M150 30 L172 6 L112 -6 L60 20 Z', '#D6A56B') +
    path('M90 52 L72 82 L-12 66 L0 40 Z', '#D6A56B') +
    rect(30, 84, 36, 8, '#A87440', r: 2);

/// A big microphone with a red slash: the app may not use the microphone.
String micOff() =>
    rect(-22, -58, 44, 84, '#4A5868', r: 22) +
    rect(-14, -48, 28, 64, '#6E9FD0', r: 14) +
    line('M-36 0 C-36 30 36 30 36 0 M0 30 V52 M-22 54 H22', '#4A5868', 7) +
    line('M-52 -62 L52 54', '#B3261E', 9);

/// A camera with a red slash: the app may not use the camera.
String cameraOff() =>
    rect(-62, -34, 124, 82, '#4A5868', r: 14) +
    rect(-26, -48, 52, 18, '#4A5868', r: 6) +
    circle(0, 8, 28, '#2B3442') +
    circle(0, 8, 19, '#6E9FD0') +
    circle(-6, 2, 6, '#D6E8F8') +
    circle(42, -20, 5, '#F4D27A') +
    line('M-70 -54 L70 66', '#B3261E', 9);
