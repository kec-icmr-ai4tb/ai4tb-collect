import 'dart:math';

/// Letters and digits that can't be mistaken for each other (no 0/O, 1/I/L).
const _alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

/// A new 12-character recovery code, shown as `ABCD-EFGH-JKMN`.
String newRecoveryCode() {
  final random = Random.secure();
  final chars = List.generate(12, (_) => _alphabet[random.nextInt(_alphabet.length)]).join();
  return formatRecoveryCode(chars);
}

/// What the person typed, without spaces or dashes, in capitals.
String normalizeRecoveryCode(String typed) => typed.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');

String formatRecoveryCode(String code) {
  final c = normalizeRecoveryCode(code);
  return [for (var i = 0; i < c.length; i += 4) c.substring(i, min(i + 4, c.length))].join('-');
}

bool looksLikeRecoveryCode(String typed) => normalizeRecoveryCode(typed).length == 12;
