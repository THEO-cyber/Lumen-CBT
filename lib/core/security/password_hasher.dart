import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Hashes and verifies passwords and student PINs with Argon2id
/// (NFR-09: "no plain text anywhere, including logs").
///
/// The encoded output is a self-describing PHC-like string
/// (`argon2id$m=<kib>$t=<iters>$p=<par>$<saltB64>$<hashB64>`) so the cost
/// parameters can be tuned later without breaking verification of
/// already-stored hashes.
class PasswordHasher {
  PasswordHasher({
    this.memoryKib = 19456, // ~19 MiB, OWASP-recommended floor for Argon2id
    this.iterations = 2,
    this.parallelism = 1,
    this.hashLengthBytes = 32,
    this.saltLengthBytes = 16,
    Random? random,
  }) : _random = random ?? Random.secure();

  final int memoryKib;
  final int iterations;
  final int parallelism;
  final int hashLengthBytes;
  final int saltLengthBytes;
  final Random _random;

  static const _prefix = 'argon2id';

  Argon2id _algorithmFor({
    required int memoryKib,
    required int iterations,
    required int parallelism,
  }) =>
      Argon2id(
        memory: memoryKib,
        iterations: iterations,
        parallelism: parallelism,
        hashLength: hashLengthBytes,
      );

  Future<String> hash(String plainText) async {
    final salt = _generateSalt();
    final algorithm = _algorithmFor(
      memoryKib: memoryKib,
      iterations: iterations,
      parallelism: parallelism,
    );
    final secretKey = await algorithm.deriveKeyFromPassword(
      password: plainText,
      nonce: salt,
    );
    final bytes = Uint8List.fromList(await secretKey.extractBytes());
    return _encode(
      memoryKib: memoryKib,
      iterations: iterations,
      parallelism: parallelism,
      salt: salt,
      hash: bytes,
    );
  }

  Future<bool> verify(String plainText, String encodedHash) async {
    final decoded = _decode(encodedHash);
    if (decoded == null) return false;
    final algorithm = _algorithmFor(
      memoryKib: decoded.memoryKib,
      iterations: decoded.iterations,
      parallelism: decoded.parallelism,
    );
    final secretKey = await algorithm.deriveKeyFromPassword(
      password: plainText,
      nonce: decoded.salt,
    );
    final actual = Uint8List.fromList(await secretKey.extractBytes());
    return _constantTimeEquals(actual, decoded.hash);
  }

  Uint8List _generateSalt() {
    final salt = Uint8List(saltLengthBytes);
    for (var i = 0; i < salt.length; i++) {
      salt[i] = _random.nextInt(256);
    }
    return salt;
  }

  String _encode({
    required int memoryKib,
    required int iterations,
    required int parallelism,
    required Uint8List salt,
    required Uint8List hash,
  }) {
    return '$_prefix\$m=$memoryKib\$t=$iterations\$p=$parallelism'
        '\$${base64Url.encode(salt)}\$${base64Url.encode(hash)}';
  }

  _DecodedHash? _decode(String encoded) {
    final parts = encoded.split(r'$');
    if (parts.length != 6 || parts[0] != _prefix) return null;
    try {
      final memoryKib = int.parse(parts[1].split('=')[1]);
      final iterations = int.parse(parts[2].split('=')[1]);
      final parallelism = int.parse(parts[3].split('=')[1]);
      final salt = Uint8List.fromList(base64Url.decode(parts[4]));
      final hash = Uint8List.fromList(base64Url.decode(parts[5]));
      return _DecodedHash(
        memoryKib: memoryKib,
        iterations: iterations,
        parallelism: parallelism,
        salt: salt,
        hash: hash,
      );
    } on FormatException {
      return null;
    }
  }

  /// Compares byte-for-byte without short-circuiting, so verification time
  /// does not leak how many leading bytes matched.
  bool _constantTimeEquals(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}

class _DecodedHash {
  _DecodedHash({
    required this.memoryKib,
    required this.iterations,
    required this.parallelism,
    required this.salt,
    required this.hash,
  });

  final int memoryKib;
  final int iterations;
  final int parallelism;
  final Uint8List salt;
  final Uint8List hash;
}
