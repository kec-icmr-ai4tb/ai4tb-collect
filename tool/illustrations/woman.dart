part of 'parts.dart';

// The young woman: her own face, not the man's with other hair. Same units and origin as
// [head] (middle of the skull, facing right), so both can take each other's place.

const _womanTop =
    'M-6 12 C-20 10 -26 -4 -24.5 -16 C-22.5 -31 -10 -39 4 -39 C17 -39 25 -31 25.4 -19.6 '
    'C25.5 -16.4 24.9 -13.6 25.2 -11.2 C26 -7.4 28.4 -4.6 30.9 -2.5 C32.3 -1.2 31.6 0.9 29.8 1.3 '
    'C28.6 1.6 27.5 1.7 27 2.3 C26.8 3.2 27 4 27.6 4.8';
const _womanChin = 'C28.7 9 28.4 10.8 27.2 11.5 C26.3 12.1 26 12.9 26.1 14 C26 17.6 23.2 20.6 18.2 21 C10.6 21.4 3 17 -2 10 Z';

/// Head and neck. With [parts] the eyebrow and lower jaw are left out, to be drawn with
/// [womanBrow] and [womanJaw].
String womanHead(Skin skin, {Face face = Face.neutral, bool parts = false}) {
  final b = StringBuffer()..write(path('M-11 2 L8.6 12 C8 22 9 31 12 41 L-14 41 C-10.8 30 -10.6 16 -11 2 Z', skin.shade));
  if (parts) {
    b
      ..write(path('$_womanTop C28.8 5.6 29.2 6.8 28.4 7.8 L22 8.4 L20 16.4 C13 19 4 16 -2 10 Z', skin.base))
      ..write(path('M28 7.4 L21.6 8 C19.8 10.6 19.8 14.4 21.4 17 L24.4 14.8 C25.8 12.8 26.8 10 27 7.4 Z', mouthDark));
  } else {
    b.write(path('$_womanTop C28.8 5.6 29.2 6.8 28.2 8 $_womanChin', skin.base));
  }
  b
    ..write(_ear(skin))
    ..write(circle(-4.4, 4.6, 1.7, gold))
    ..write(ellipse(16.4, 0.6, 4.6, 2.9, '#D9695A', opacity: 0.22))
    ..write(_womanHair)
    ..write(path('M14.4 -8.6 Q18.6 -13.4 23 -9.6 Q19.4 -6.2 14.4 -8.6 Z', '#FFFFFF'))
    ..write(ellipse(19.9, -9.5, 2.05, 2.6, eyeDark))
    ..write(circle(20.6, -10.5, 0.62, '#FFFFFF'))
    ..write(line('M11.9 -9.7 Q13.2 -8.9 14.2 -8.8 Q18.4 -14 23.5 -10', eyeDark, 1.6))
    ..write(line('M27.2 -0.1 Q28.2 -1.2 29.5 -0.2', skin.shade, 1.1))
    ..write(path('M23.9 7.9 C25.4 6.4 26.6 5.3 27.7 4.9 C28.8 5.7 29.2 6.8 28.4 7.9 Z', skin.lip));
  if (!parts) {
    b
      ..write(womanBrow(hairBlack))
      ..write(_lowerLip(skin))
      ..write(line(face == Face.smile ? 'M28 8 Q25.6 9 22.9 6.9' : 'M28 8 L23.9 8.1', mouthDark, 0.9))
      ..write(_womanUnderChin(skin));
  }
  return b.toString();
}

String _lowerLip(Skin skin) => path('M23.9 8 L28.3 8 C28.8 9.2 28.3 10.8 27.2 11.4 C25.7 11.2 24.6 9.8 23.9 8 Z', skin.lip);

String _womanUnderChin(Skin skin) => path('M18 19.4 C11.6 20.2 5 16 1 9.6 C6 13.6 12 16.4 18.4 17.8 Z', skin.shade, opacity: 0.45);

String womanJaw(Skin skin) =>
    path('M-2 10 L5 5 L21 7.6 L28 8 $_womanChin', skin.base) +
    _womanUnderChin(skin) +
    _lowerLip(skin) +
    line('M27.8 8.1 L23.9 8.1', mouthDark, 0.9);

String womanBrow(HairColour hair) => line('M12.8 -15.6 Q18 -19.6 24 -16.8', hair.base, 1.9);

String womanEyelid(Skin skin) =>
    path('M10.6 -9.6 Q18.4 -18.4 24.9 -10.6 Q20.4 -3.6 11.6 -7.6 Z', skin.base) +
    line('M12.2 -7.4 Q13.4 -7.6 14.2 -8.2 Q18.8 -5 23.4 -9', eyeDark, 1.6);

String womanTalkingMouth(Skin skin) =>
    path('M28.4 7.4 C26 6.8 23.6 7.4 23.6 9 C23.8 11 26 12.2 27.6 11.6 Z', mouthDark) +
    path('M23.7 9.4 C24 11.2 26 12.4 27.6 11.6 L27.9 10.4 C26.4 11 24.8 10.6 23.7 9.4 Z', skin.lip);

/// Side-parted, swept back over the ear to the nape, one loose strand at the temple.
final _womanHair =
    path(
      'M25.4 -20.6 C22.8 -26.6 17 -29 12 -27.4 C9.6 -20 5.6 -13.6 -0.4 -11.4 C-3.4 -14.2 -8.4 -13.4 -9.6 -8.6 '
      'C-10.4 -3.8 -9.4 2 -7.6 7.4 C-9.6 12.4 -14 14 -18.4 11.4 C-26.4 5.4 -29.4 -6 -28.6 -16.4 '
      'C-27.4 -34 -12.6 -44.8 5.8 -44 C19 -43.2 28.4 -34 25.4 -20.6 Z',
      hairBlack.base,
    ) +
    path('M10.6 -29.6 C6.4 -21 4 -12.6 4.6 -4 C4.8 -0.6 5.4 1.6 6.6 3.6 C6.4 -5 8 -14.6 13.6 -22.6 L13.6 -28.4 Z', hairBlack.base) +
    line('M12 -30.6 C2 -27.6 -10 -19 -17.4 -3.4', hairBlack.light, 1.5) +
    line('M8 -36 C-4 -34.6 -16 -27 -21.6 -12.4', hairBlack.light, 2.2) +
    line('M15.4 -35.8 C19.4 -34.2 22.2 -31 23.2 -27', hairBlack.light, 1.6);

/// A small bun at the nape. Draw it before the head.
String bun() => circle(-24.6, 5.4, 8.6, hairBlack.base) + line('M-30 2.4 C-27.6 -0.6 -22.6 -0.8 -20 2', hairBlack.light, 1.8);

/// Where the ponytail is tied; it swings around this point.
const ponytailKnot = (-20.0, 7.0);

String ponytail() =>
    path(
      'M-15.4 4 C-23 3 -29 9.6 -31 19 C-33.4 31 -33 45 -37.6 59 C-38.6 62.4 -40.6 65.4 -43 67.4 '
      'C-35 68.4 -27.4 62 -23.6 51.6 C-19.4 39.6 -20.6 25 -13.6 13.4 Z',
      hairBlack.base,
    ) +
    line('M-21.6 13.6 C-27 23 -26 38 -31 52.6', hairBlack.light, 1.6) +
    line('M-18 16.6 C-22 26 -21.6 36 -25.4 46', hairBlack.light, 1.2) +
    path('M-23.6 6 C-21.6 2.2 -16.4 2.4 -14 6 L-14.8 11.4 C-18 9.4 -21.2 9.8 -23.4 11.8 Z', dupattaGold.base);

// ---------------------------------------------------------------- close-up

String womanBustBody() =>
    path('M-46 128 C-47 74 -37 42 -12 29 C0 31 8 34.4 13 38.4 C24 43 31.4 53 34.6 66 C37 76 36.6 96 38 128 Z', kurtaCoral.base) +
    path('M-46 128 C-47 74 -37 42 -12 29 L-5 30.6 C-22 46 -29.4 80 -28 128 Z', kurtaCoral.shade);

/// The dupatta around the neck, falling over the chest, and the neckline under it.
String womanBustFront() =>
    path(
      'M-12.6 27.4 C-4 32 5 35.4 13.4 36.6 C25 42 33 53.6 35.6 67 C22 71.6 0 62 -12 48.6 C-17 43 -21.6 38 -24.6 35.4 Z',
      dupattaGold.base,
    ) +
    path(
      'M-24.6 35.4 C-21.6 38 -17 43 -12 48.6 C0 62 22 71.6 35.6 67 L34.6 62.4 C20 65 2 56 -8 44.4 C-12 39.8 -16.4 35.4 -19.4 32.4 Z',
      dupattaGold.shade,
    ) +
    line('M-10.6 33 C-2 42.6 14 52.6 31.4 54.6', dupattaGold.shade, 1.5) +
    line('M-4.6 33.6 C4 40 14 44.4 25.4 45.8', dupattaGold.shade, 1.3);
