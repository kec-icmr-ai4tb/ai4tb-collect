part of 'parts.dart';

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
String xrayFilm({double w = 80, double h = 96}) =>
    rect(0, 0, w, h, '#1C2430', r: 3) +
    g(
      path('M38 14 C30 14 22 22 16 36 C10 52 10 72 14 84 C22 88 32 86 36 80 C38 60 38 32 38 14 Z', '#6D7F93') +
          path('M42 14 C50 14 58 22 64 36 C70 52 70 72 66 84 C58 88 48 86 44 80 C42 60 42 32 42 14 Z', '#6D7F93') +
          rect(37.6, 8, 4.8, 80, '#C9D3DE', r: 2.4) +
          line(
            'M37 26 C28 26 20 30 15 38 M37 36 C28 36 19 41 13.6 50 M37 46 C28 46 19 52 13 61 M37 56 C29 56 20 62 14 71 '
                'M43 26 C52 26 60 30 65 38 M43 36 C52 36 61 41 66.4 50 M43 46 C52 46 61 52 67 61 M43 56 C51 56 60 62 66 71',
            '#D7E0EA',
            2.2,
            opacity: 0.85,
          ) +
          path('M30 68 C34 62 44 60 50 66 C52 74 46 80 38 80 C32 80 28 76 30 68 Z', '#A9B7C6', opacity: 0.8) +
          line('M14 10 C22 6 30 8 36 12 M66 10 C58 6 50 8 44 12', '#D7E0EA', 2.4),
      s: w / 80,
    );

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
String handwriting() => line('M30 54 c3 -9 7 -9 8 0 s5 8 8 0 s5 -9 8 0 s5 8 8 0 s5 -9 8 0 s5 8 8 0 s5 -8 8 0', '#0B4F8A', 2.4);

/// A right hand writing with a pen, nib at (0, 0); the arm comes from the right in a white coat.
/// The index finger lies along the pen, the thumb across it, the other fingers are curled under.
String penHand(Skin skin) {
  String curled(String d, double width) => line(d, skin.shade, width + 2) + line(d, skin.base, width);
  final pen = g(
    path('M-1 -3 L1 -3 L0.4 0 L-0.4 0 Z', eyeDark) +
        path('M-3.6 -11 L3.6 -11 L1 -2.6 L-1 -2.6 Z', '#E8D7B8') +
        rect(-3.8, -92, 7.6, 82, '#0B4F8A', r: 2) +
        rect(-3.8, -92, 2.4, 82, '#2F76B5', r: 1.2) +
        rect(-4.4, -94, 8.8, 26, '#083B68', r: 3) +
        rect(2.6, -90, 2.6, 19, '#9DB8D3', r: 1.3),
    rotate: 45,
  );
  return path('M94 -34 L240 -6 L240 88 L88 18 Z', coatWhite.base) +
      path('M89 8 L240 66 L240 88 L88 18 Z', coatWhite.shade) +
      curled('M58 13 L40.6 12.6', 8.6) +
      curled('M56 5 L33.6 4', 9.6) +
      curled('M52 -4 L27.4 -5.4', 10.2) +
      path('M36 -47 C46 -56 60 -55 72 -47 C81 -41 89 -36 98 -33 L92 16 C84 20 75 21.4 66 20.4 C56 19.4 49 14 46 6 C42 -2 38 -8 34 -12 L24 -20 Z', skin.base) +
      path('M92 16 C84 20 75 21.4 66 20.4 C58 19.6 52 16 48.4 10.4 C58 14 78 12 93.4 4 Z', skin.shade, opacity: 0.6) +
      line('M15.4 -28.6 L33.4 -46.2 C38.6 -51 45 -51.6 52 -49.4', skin.base, 11) +
      path('M11.4 -28.8 C11.2 -32 14.4 -35.4 17.6 -35 C19 -33 17.6 -30 15.4 -28 C13.8 -26.8 11.8 -27 11.4 -28.8 Z', _nail) +
      line('M27.6 -47.2 C28.8 -46.4 29.8 -45.4 30.6 -44.2', skin.shade, 1.2) +
      pen +
      path('M70 -37 C58 -34 46 -29.4 36 -27.4 C31 -26.6 25 -27 20.6 -25.8 C15.4 -24.2 13.4 -20 14.8 -16.6 C16.4 -13 21 -12.2 26 -12.4 '
          'C36 -12.6 44 -10 52 -4 L72 -4 Z', skin.base) +
      line('M66 -35.8 C56 -33.4 46 -29.4 36 -27.4 C31 -26.6 25 -27 20.6 -25.8', skin.shade, 1.4) +
      path('M20 -12.6 C36 -13.6 45 -10.6 52 -4 C45 -8.4 37 -9.8 26 -10.2 Z', skin.shade) +
      line('M34 -0.4 L45 0.2 M42 8.7 L51 9.4', skin.shade, 1.2) +
      path('M15.4 -19.8 C15.8 -23 19 -24.6 23.6 -24.4 C25.4 -22.6 25 -19.6 23 -18.4 C20 -17.4 16.4 -17.4 15.4 -19.8 Z', _nail) +
      line('M34.6 -24 C35.6 -22.6 36 -21 35.8 -19.4', skin.shade, 1.1) +
      path('M92 -37 L102.4 -35 L97 24 L86 19 Z', '#8FB8E0');
}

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

/// The back of a right hand pointing up, fingertip at (0, 0), with a white-coat sleeve below:
/// the thumb is tucked in on the left, the other fingers are folded away behind their knuckles.
String pointingHand(Skin skin) =>
    path('M-8 88 L29 88 L40 140 L-20 140 Z', coatWhite.base) +
    path('M20 88 L29 88 L40 140 L27 140 Z', coatWhite.shade) +
    path('M-1 74 C-10 69 -16.6 60 -17.2 50 C-17.6 44 -16.4 37.4 -12.8 36 C-9 34.8 -6.8 38 -6.8 42 C-6.8 47 -4 50 0 53 Z', skin.shade) +
    path('M-1 74 C-10 69 -16 60 -16.6 50 C-17 44.4 -15.8 38.6 -12.8 37.4 C-9.8 36.4 -8.2 39 -8.2 42.6 C-8.2 48 -6 52 -2 55 Z', skin.base) +
    path('M-14.6 41.4 C-13.8 38.6 -10.8 38.4 -10.4 41 C-10.2 43.4 -10.8 45.6 -12 46.4 C-13.8 46.6 -15 44 -14.6 41.4 Z', _nail) +
    path('M-5 5.4 C-5 -1.8 5 -1.8 5 5.4 C5 10 5.6 14 5.8 18 C6 23 6.2 28 6.6 33.6 C8 28.8 16.4 28.6 18 35 '
        'C20 31.6 26.6 32.8 27.6 39 C30 36.6 35.4 39 35.6 45 C36.4 55 33 64 28 71 C25.4 75.4 25 82 25.4 92 L-4.4 92 '
        'C-4 82 -5 76 -7 69 C-9.4 60 -8.2 50 -7 42 C-6.2 35 -6 28 -5.8 20 C-5.6 14 -5 10 -5 5.4 Z', skin.base) +
    path('M35.6 47 C36 56 33 64 28 71 C25.4 75.4 25 82 25.4 92 L17 92 C17 81 19 74 23.6 67.6 C29 60.6 33.4 55 35.6 47 Z', skin.shade, opacity: 0.5) +
    line('M6.6 33.6 C7 38 7 41 6.6 44 M18 35 C18.6 39 18.4 42 17.8 45 M27.6 39 C28.2 42.4 28 45 27.4 47.6', skin.shade, 1.4) +
    line('M9.6 37.4 Q12.4 35.6 15 37.6 M20.6 40.4 Q23 39 25.2 41 M29.8 45 Q31.8 44 33.4 45.8', skin.shade, 1.1) +
    path('M-3.2 4.6 C-3.2 0.8 3.2 0.8 3.2 4.6 L3 8.4 C2 10.2 -2 10.2 -3 8.4 Z', _nail) +
    line('M-2.6 15.4 Q0 14.2 2.6 15.4 M-3 26 Q0 24.4 3 26 M-2.6 28 Q0 26.8 2.6 28', skin.shade, 1.1) +
    rect(-10, 84, 41, 9.4, '#8FB8E0', r: 2);

// ---------------------------------------------------------------- small layers

String tickBadge({double r = 18}) =>
    circle(0, 0, r, '#1B6E34') +
    line('M${_n(-r * 0.45)} 0 L${_n(-r * 0.1)} ${_n(r * 0.35)} L${_n(r * 0.5)} ${_n(-r * 0.32)}', '#FFFFFF', r * 0.2);

String slash(double r) => line('M${_n(-r * 0.7)} ${_n(-r * 0.7)} L${_n(r * 0.7)} ${_n(r * 0.7)}', '#B3261E', 6);

String coughArcs() =>
    line('M0 -8 Q6 0 0 8', '#0B4F8A', 3.4) + line('M10 -16 Q20 0 10 16', '#0B4F8A', 3.4) + line('M20 -24 Q34 0 20 24', '#0B4F8A', 3.4);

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

// ---------------------------------------------------------------- the PIN screen

/// A pair of lungs, about 60 x 56, centred on (0, 0).
String lungs(String fill, String airway) {
  const lobe = 'M-5 -8 C-9 -19 -17 -17 -21 -7 C-27 6 -29 18 -26 25 C-24 29 -17 27 -11 23 C-6 20 -5 17 -5 11 Z';
  return path(lobe, fill) +
      g(path(lobe, fill), flip: true) +
      line('M0 -28 V-12 L-12 0 M0 -12 L12 0', airway, 3.6) +
      line('M-12 0 L-18 6 M-12 0 L-12 10 M12 0 L18 6 M12 0 L12 10', '#FFFFFF', 1.8, opacity: 0.75);
}

/// A form on a blue board with lungs at the top and three empty boxes;
/// top-left at (0, 0), 128 x 168. The boxes are at x = 22, y = 92, 114 and 136.
String collectClipboard() {
  final b = StringBuffer()
    ..write(rect(0, 0, 128, 168, '#0B4F8A', r: 12))
    ..write(rect(9, 14, 110, 145, '#FFFFFF', r: 6))
    ..write(rect(38, -6, 52, 18, '#AEBCCB', r: 6))
    ..write(rect(52, -11, 24, 10, steel, r: 5))
    ..write(g(lungs('#E58A94', '#0B4F8A'), x: 64, y: 52));
  for (var i = 0; i < 3; i++) {
    final y = 92.0 + i * 22;
    b
      ..write('<rect x="22" y="${_n(y)}" width="14" height="14" rx="4" fill="#FFFFFF" stroke="#B4C5D6" stroke-width="1.8"/>')
      ..write(rect(45, y + 4, 58 - i * 9.0, 6, '#DCE5EE', r: 3));
  }
  return b.toString();
}

/// A ticked box that covers one box of [collectClipboard]; centre at (0, 0).
String tickedBox() => rect(-8, -8, 16, 16, '#1B6E34', r: 4.6) + line('M-4 0.4 L-1.2 3.2 L4.2 -3', '#FFFFFF', 2.4);

/// A phone recording a cough: a sound wave above a round microphone button
/// (button centre at (35, 94)); top-left at (0, 0), 70 x 130.
String phoneRecording() {
  const heights = [6.0, 12.0, 30.0, 20.0, 9.0, 26.0, 36.0, 16.0, 7.0];
  final b = StringBuffer(phoneUpright(screen: '#FFFFFF'))..write(rect(20, 20, 30, 4.6, '#C9D6E3', r: 2.3));
  for (final (i, h) in heights.indexed) {
    b.write(rect(11.6 + i * 5.4, 52 - h / 2, 3.4, h, i == 2 || i == 3 || i == 5 || i == 6 ? '#0B4F8A' : '#8FB8E0', r: 1.7));
  }
  b
    ..write(circle(35, 94, 14, '#0B4F8A'))
    ..write(rect(32, 85.6, 6, 10.4, '#FFFFFF', r: 3))
    ..write(line('M29.4 93 C29.4 100.6 40.6 100.6 40.6 93 M35 99 V102', '#FFFFFF', 1.8));
  return b.toString();
}

/// An X-ray film with a pale edge; top-left at (0, 0), 92 x 110.
String framedFilm() => rect(0, 0, 92, 110, '#FFFFFF', r: 8) + g(xrayFilm(w: 80, h: 98), x: 6, y: 6);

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
    path(
      'M4 56 C4 50 8 46 14 46 L168 46 C174 46 176 50 175 56 L166 124 C165 128 162 130 158 130 L14 130 C10 130 7 128 7 124 Z',
      '#F0C05A',
    ) +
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

/// A loudspeaker, centred on (0, 0). Its sound is drawn with [speakerWaves].
String speaker() =>
    rect(-19, -8, 12, 16, '#5B7086', r: 3) +
    path('M-10 -7 L3 -17 C4.6 -18 6 -17.2 6 -15.4 L6 15.4 C6 17.2 4.6 18 3 17 L-10 7 Z', '#40566E');

String speakerWaves() => line('M12 -7 Q17 0 12 7', '#5B9BD5', 3.6) + line('M18.6 -13 Q27.4 0 18.6 13', '#5B9BD5', 3.6);
