part of 'parts.dart';

// People are drawn in parts, back to front, so the app can move them: bodies breathe,
// heads nod, eyelids blink, arms wave. Each function draws one part; all parts of a person
// use the same origin (the base of the neck) unless noted.

/// The hinge of [jaw], in head units.
const jawJoint = (2.0, 5.0);

// ---------------------------------------------------------------- sitting, facing right; floor at y = 176

String seatedLower(Skin skin, Outfit outfit) => _chairBack() + _legs(skin, outfit, far: true) + _legs(skin, outfit, far: false);

String seatedTorso(Skin skin, Outfit outfit) => _torsoBack(outfit) + _torso(skin, outfit);

/// The seat and front legs of the chair, over the lower edge of [seatedTorso].
String seatedSeat() => _chairSeat();

/// Collar and one arm, over the head's neck. The arm rests on the knee unless [arms] is given.
String seatedFront(Skin skin, Outfit outfit, {String extras = '', String? arms}) =>
    _collar(skin, outfit) + extras + (arms ?? _armOnKnee(skin, outfit));

// ---------------------------------------------------------------- standing health worker, facing right; floor at y = 250

String standingBody(Outfit outfit) {
  final legs = _bottom(outfit);
  final inner = outfit == Outfit.coatSalwar ? salwarLavender : shirtBlue;
  return path('M-16 100 L4 100 L1 236 L-13 236 Z', legs.shade) +
      g(_shoe(), x: -14) +
      path('M-6 100 L14 100 C14 150 12 200 10 236 L-4 236 C-6 200 -7 150 -6 100 Z', legs.base) +
      _shoe() +
      path('M-14 2 C-25 6 -29.4 28 -28.4 56 C-28 90 -26 140 -24 172 L-10 172 L-6 4 Z', coatWhite.shade) +
      path('M-6 1 L9 1 C15 8 19 18 20 30 L21 96 L8 96 L4 10 Z', inner.base) +
      path(
        'M-12 1 C-22.6 4.6 -26.6 26 -25.8 54 C-25.4 90 -23.6 140 -22 172 L22 172 C22 140 22.4 100 22.6 80 '
        'C22.6 60 21.6 40 19.6 26 L12 40 L6 6 Z',
        coatWhite.base,
      ) +
      path(
        'M-12 1 C-22.6 4.6 -26.6 26 -25.8 54 C-25.4 90 -23.6 140 -22 172 L-14 172 C-16 130 -18.4 90 -18.6 50 '
        'C-18.4 26 -14 8 -6 2.6 Z',
        coatWhite.shade,
      ) +
      path('M6 6 L12 40 L19.6 26 C19 20 17 12 13 6 L9 2 Z', coatWhite.shade) +
      rect(6, 112, 14, 3, coatWhite.shade, r: 1.5);
}

String standingFront({bool stethoscope = false}) =>
    path('M-12 1 C-8 -1.6 -2 -2 2 -1.4 L8 14 L4 16 Z', coatWhite.shade, opacity: 0.8) + idBadge() + (stethoscope ? _stethoscope() : '');

/// The forearm and open palm of a waving arm; it turns around the elbow at (34, 30).
/// Draw it before [wavingUpperArm].
String wavingForearm(Skin skin) =>
    path('M28 34 C26 26 36 22 40 28 L62 -6 C58 -12 50 -12 48 -6 Z', coatWhite.base) +
    circle(34, 30, 6.4, coatWhite.base) +
    path('M48 -6 C51 -10 59 -10 62 -6 L60.6 -2 C57 -5 52 -5 47.4 -2 Z', '#8FB8E0') +
    g(_openPalm(skin), x: 55, y: -7, rotate: 22);

String wavingUpperArm() {
  const upper = 'M-13 12 C-14 0 6 -2 8.6 12 L36 24 C42 27 40 37 32 36.6 L28 34 Z';
  return g(path(upper, coatWhite.shade), x: -2.4, y: 1.6) +
      path(upper, coatWhite.base) +
      line('M30 27 C33 25.4 36.6 26 38 29', coatWhite.shade, 1.6);
}

/// Upper arm down, forearm forward with a phone.
String armWithPhone(Skin skin) {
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

// ---------------------------------------------------------------- close-ups (head and shoulders); origin = middle of the skull

/// Shoulders of the man, drawn well below the edge of the picture so they can move.
String bustBody() =>
    path('M-50 128 C-52 70 -40 36 -12.4 27 C0 29.6 8 33.6 14 37.4 C36 44 50 70 50 128 Z', kurtaTeal.base) +
    path('M-50 128 C-52 70 -40 36 -12.4 27 L-5 29 C-24 44 -32 80 -30 128 Z', kurtaTeal.shade);

/// Collar and buttons, over the head's neck.
String bustFront() => g(
  path('M-12.4 31 C0 33.6 8 37.6 14 41.4 L14.4 45.4 C8 41.4 0 37.4 -12.4 35 Z', kurtaTeal.shade) +
      line('M14 40 C16 48 17 56 17.4 66', kurtaTeal.shade, 1.8) +
      circle(16.2, 50, 1.6, '#E8F1EE') +
      circle(17, 60, 1.6, '#E8F1EE'),
  y: -4,
);
