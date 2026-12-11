import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:lumen/core/id_generator.dart';

/// A stable id for this installation, stamped onto every row's
/// `origin_device_id` so a future sync can tell which machine a record
/// came from (section 2.4, section 6).
class DeviceIdProvider {
  DeviceIdProvider({
    FlutterSecureStorage? storage,
    IdGenerator? idGenerator,
  })  : _storage = storage ?? const FlutterSecureStorage(),
        _idGenerator = idGenerator ?? const UuidV7Generator();

  final FlutterSecureStorage _storage;
  final IdGenerator _idGenerator;

  static const _storageKey = 'lumen.device_id.v1';

  Future<String> getOrCreateDeviceId() async {
    final existing = await _storage.read(key: _storageKey);
    if (existing != null && existing.isNotEmpty) return existing;

    final generated = _idGenerator.generate();
    await _storage.write(key: _storageKey, value: generated);
    return generated;
  }
}
