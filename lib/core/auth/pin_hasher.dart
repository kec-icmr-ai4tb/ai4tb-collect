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
  final first = ByteData.sublistView(Uint8List.fromList(Hmac(sha256, password).convert([...salt, 0, 0, 0, 1]).bytes));
  final u = Uint32List(8);
  for (var i = 0; i < 8; i++) {
    u[i] = first.getUint32(i * 4);
  }
  final result = Uint32List.fromList(u);

  final key = Uint8List(64)..setAll(0, password.length > 64 ? sha256.convert(password).bytes : password);
  final w = Uint32List(64);
  final inner = _keyedState(key, 0x36, w);
  final outer = _keyedState(key, 0x5c, w);
  final state = Uint32List(8);
  for (var i = 1; i < iterations; i++) {
    _hashDigest(state..setAll(0, inner), u, w);
    u.setAll(0, state);
    _hashDigest(state..setAll(0, outer), u, w);
    for (var j = 0; j < 8; j++) {
      final v = state[j];
      u[j] = v;
      result[j] ^= v;
    }
  }

  final out = ByteData(32);
  for (var i = 0; i < 8; i++) {
    out.setUint32(i * 4, result[i]);
  }
  return out.buffer.asUint8List();
}

/// SHA-256 state after the HMAC key block. It is the same in every round, so it is worked
/// out once; package:crypto redoes it each time, which made unlocking slow.
Uint32List _keyedState(Uint8List key, int pad, Uint32List w) {
  for (var i = 0; i < 16; i++) {
    w[i] = (key[i * 4] ^ pad) << 24 | (key[i * 4 + 1] ^ pad) << 16 | (key[i * 4 + 2] ^ pad) << 8 | (key[i * 4 + 3] ^ pad);
  }
  final state = Uint32List.fromList(const [
    0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19, //
  ]);
  _compress(state, w);
  return state;
}

/// Adds a 32-byte digest, the last block after one key block (768 bits in total).
void _hashDigest(Uint32List state, Uint32List digest, Uint32List w) {
  w.setAll(0, digest);
  w[8] = 0x80000000;
  w.fillRange(9, 15, 0);
  w[15] = 768;
  _compress(state, w);
}

const _mask = 0xffffffff;

/// One SHA-256 block (FIPS 180-4); [w] holds its 16 words and is used as work space.
void _compress(Uint32List state, Uint32List w) {
  for (var i = 16; i < 64; i++) {
    final x = w[i - 15], y = w[i - 2];
    final s0 = (x >>> 7 | x << 25) ^ (x >>> 18 | x << 14) ^ (x >>> 3);
    final s1 = (y >>> 17 | y << 15) ^ (y >>> 19 | y << 13) ^ (y >>> 10);
    w[i] = w[i - 16] + (s0 & _mask) + w[i - 7] + (s1 & _mask);
  }
  var a = state[0], b = state[1], c = state[2], d = state[3];
  var e = state[4], f = state[5], g = state[6], h = state[7];
  for (var i = 0; i < 64; i++) {
    final s1 = ((e >>> 6 | e << 26) ^ (e >>> 11 | e << 21) ^ (e >>> 25 | e << 7)) & _mask;
    final t1 = h + s1 + ((e & f) ^ (~e & _mask & g)) + _k[i] + w[i];
    final s0 = ((a >>> 2 | a << 30) ^ (a >>> 13 | a << 19) ^ (a >>> 22 | a << 10)) & _mask;
    final t2 = s0 + ((a & b) ^ (a & c) ^ (b & c));
    h = g;
    g = f;
    f = e;
    e = (d + t1) & _mask;
    d = c;
    c = b;
    b = a;
    a = (t1 + t2) & _mask;
  }
  state[0] += a;
  state[1] += b;
  state[2] += c;
  state[3] += d;
  state[4] += e;
  state[5] += f;
  state[6] += g;
  state[7] += h;
}

final _k = Uint32List.fromList(const [
  0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5, //
  0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
  0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
  0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
  0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
  0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
  0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
  0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
]);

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
