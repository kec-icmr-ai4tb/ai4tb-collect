import 'dart:convert';

import 'package:ai4tb_collect/core/auth/pin_hasher.dart';
import 'package:ai4tb_collect/core/auth/recovery_code.dart';
import 'package:ai4tb_collect/core/db/worker_repository.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

String _hex(List<int> bytes) => bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

/// The plain, slow way, straight from RFC 8018.
List<int> _reference(List<int> password, List<int> salt, int iterations) {
  final hmac = Hmac(sha256, password);
  var u = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
  final result = [...u];
  for (var i = 1; i < iterations; i++) {
    u = hmac.convert(u).bytes;
    for (var j = 0; j < 32; j++) {
      result[j] ^= u[j];
    }
  }
  return result;
}

void main() {
  test('the fast hash gives the same result as the plain one, so stored PINs keep working', () {
    for (var n = 0; n < 60; n++) {
      final password = [for (var i = 0; i < n * 2; i++) (i * 73 + n * 151) & 255];
      final salt = [for (var i = 0; i < 16; i++) (i * 199 + n * 37) & 255];
      expect(pbkdf2Sha256(password, salt, 1 + n * 3), _reference(password, salt, 1 + n * 3), reason: 'case $n');
    }
  });

  test('PBKDF2-HMAC-SHA256 matches the published test vectors (RFC 7914 §11)', () {
    expect(
      _hex(pbkdf2Sha256(utf8.encode('password'), utf8.encode('salt'), 1)),
      '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b',
    );
    expect(
      _hex(pbkdf2Sha256(utf8.encode('password'), utf8.encode('salt'), 4096)),
      'c5e478d59288c841aa530db6845c4c8d962893a001ce4e11a4963873aa98134a',
    );
  });

  test('a PIN is stored only as a salted hash and checks correctly', () async {
    const hasher = PinHasher(iterations: 500);
    final a = await hasher.hash('1234');
    final b = await hasher.hash('1234');
    expect(a.hash, isNot(contains('1234')));
    expect(a.salt, isNot(b.salt), reason: 'every PIN gets its own salt');
    expect(a.hash, isNot(b.hash));
    expect(await hasher.verify('1234', a), isTrue);
    expect(await hasher.verify('1235', a), isFalse);
    expect(PinHasher.defaultIterations, greaterThanOrEqualTo(100000));
  });

  test('wrong PINs: four free tries, then 30 s doubling up to 15 minutes', () {
    expect([for (var n = 1; n <= 4; n++) lockoutAfter(n)], everyElement(isNull));
    expect(lockoutAfter(5), const Duration(seconds: 30));
    expect(lockoutAfter(6), const Duration(minutes: 1));
    expect(lockoutAfter(7), const Duration(minutes: 2));
    expect(lockoutAfter(9), const Duration(minutes: 8));
    expect(lockoutAfter(10), const Duration(minutes: 15));
    expect(lockoutAfter(50), const Duration(minutes: 15));
  });

  test('recovery codes: 12 unmistakable characters in groups of 4; typing is forgiving', () {
    final codes = {for (var i = 0; i < 50; i++) newRecoveryCode()};
    expect(codes, hasLength(50));
    for (final c in codes) {
      expect(c, matches(RegExp(r'^[A-Z2-9]{4}-[A-Z2-9]{4}-[A-Z2-9]{4}$')));
      expect(c, isNot(matches(RegExp('[01OIL]'))));
    }
    expect(normalizeRecoveryCode(' abcd efgh-jkmn '), 'ABCDEFGHJKMN');
    expect(formatRecoveryCode('abcdefghjkmn'), 'ABCD-EFGH-JKMN');
    expect(looksLikeRecoveryCode('abcd-efgh-jkm'), isFalse);
  });
}
