import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Generates and retrieves the database encryption key, keeping it in the
/// OS-protected credential store (DPAPI on Windows, Keychain on macOS,
/// libsecret on Linux) instead of anywhere in code or app config (NFR-07).
class EncryptionKeyStore {
  EncryptionKeyStore({FlutterSecureStorage? storage, Random? random})
      : _storage = storage ?? const FlutterSecureStorage(),
        _random = random ?? Random.secure();

  final FlutterSecureStorage _storage;
  final Random _random;

  static const _storageKey = 'lumen.database_encryption_key.v1';
  static const _keyLengthBytes = 32; // 256-bit, for AES-256 via SQLCipher.

  /// Returns the existing key, or generates and persists a new random one
  /// on first run ("key derived per installation", NFR-07).
  Future<String> getOrCreateKey() async {
    final existing = await _storage.read(key: _storageKey);
    if (existing != null && existing.isNotEmpty) return existing;

    final generated = _generateKey();
    await _storage.write(key: _storageKey, value: generated);
    return generated;
  }

  String _generateKey() {
    final bytes = Uint8List.fromList(
      List.generate(_keyLengthBytes, (_) => _random.nextInt(256)),
    );
    return base64UrlEncode(bytes);
  }
}
