import 'package:uuid/uuid.dart';

/// Every row in the system is keyed by a time-ordered UUID (v7), per the
/// data-model constraint that IDs must be safe to merge across machines
/// once a later release introduces sync (section 6).
abstract class IdGenerator {
  String generate();
}

class UuidV7Generator implements IdGenerator {
  const UuidV7Generator();

  static const _uuid = Uuid();

  @override
  String generate() => _uuid.v7();
}
