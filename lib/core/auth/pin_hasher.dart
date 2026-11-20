import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// A stored PIN (or recovery code): never the PIN itself, only its PBKDF2 hash.
class PinHash {
  const PinHash({required this.hash, required this.salt, required this.iterations});

  /// Base64.
  final String hash;
  final String salt;
  final int iterations;
}

/// PBKDF2-HMAC-SHA256 (RFC 8018) with a 32-byte output.
Uint8List pbkdf2Sha256(List<int> password, List<int> salt, int iterations) {
  final hmac = Hmac(sha256, password);
  final first = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
  final result = Uint8List.fromList(first);
  var u = first;
  for (var i = 1; i < iterations; i++) {
    u = hmac.convert(u).bytes;
    for (var j = 0; j < result.length; j++) {
      result[j] ^= u[j];
    }
  }
  return result;
}

/// Hashes and checks PINs in a background isolate, so the screen never freezes.
class PinHasher {
  const PinHasher({this.iterations = defaultIterations});

  static const defaultIterations = 120000;

  final int iterations;

  Future<PinHash> hash(String pin) async {
    final random = Random.secure();
    final salt = Uint8List.fromList(List<int>.generate(16, (_) => random.nextInt(256)));
    final n = iterations;
    final hash = await Isolate.run(() => pbkdf2Sha256(utf8.encode(pin), salt, n));
    return PinHash(hash: base64Encode(hash), salt: base64Encode(salt), iterations: n);
  }

  Future<bool> verify(String pin, PinHash stored) async {
    final salt = base64Decode(stored.salt);
    final n = stored.iterations;
    final hash = await Isolate.run(() => pbkdf2Sha256(utf8.encode(pin), salt, n));
    return _sameBytes(hash, base64Decode(stored.hash));
  }
}

/// Compares in constant time.
bool _sameBytes(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}
