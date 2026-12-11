import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';

import 'package:lumen/infrastructure/db/tables.dart';

part 'app_database.g.dart';

/// The single local database. Every table from section 6.1 of the SRS is
/// registered here; `schemaVersion`/`migration` is the one place future
/// schema changes are threaded through (section 2.4: offline data must
/// merge safely later, so migrations are never skipped).
@DriftDatabase(tables: [
  Schools,
  AcademicSessions,
  Users,
  StudentProfiles,
  SchoolClasses,
  Subjects,
  TeacherSubjects,
  Topics,
  Questions,
  QuestionOptions,
  Exams,
  ExamQuestions,
  ExamAssignments,
  Attempts,
  Answers,
  ExamResults,
  AuditLogs,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens (creating on first run) the encrypted on-disk database used by
  /// the real app. [encryptionKey] comes from [EncryptionKeyStore], which
  /// keeps it in the OS keychain rather than in code or config (NFR-07).
  factory AppDatabase.open({
    required String encryptionKey,
    String fileName = 'lumen.db',
  }) =>
      AppDatabase(_openConnection(
        encryptionKey: encryptionKey,
        fileName: fileName,
      ));

  /// Unencrypted in-memory database for tests and preview/demo sessions
  /// that must never touch real student data. Enforces the same
  /// `foreign_keys` pragma as the real connection so tests exercise the
  /// same constraints production runs under.
  factory AppDatabase.memory() => AppDatabase(NativeDatabase.memory(
        setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON;'),
      ));

  // Every timestamp in this app flows through [Clock], which always
  // returns UTC (see its doc comment). Drift's default unix-timestamp
  // storage round-trips a DateTime's *instant* correctly but reads it
  // back with `isUtc: false`, silently turning every persisted
  // timestamp into a local-flagged one; since Dart's `DateTime.==`
  // considers that flag, an entity read from the database would then
  // never equal the UTC one that was written. Text storage preserves
  // the UTC marker, so this cannot happen.
  @override
  DriftDatabaseOptions get options => const DriftDatabaseOptions(storeDateTimeAsText: true);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) async {
          await migrator.createAll();
        },
      );
}

LazyDatabase _openConnection({
  required String encryptionKey,
  required String fileName,
}) {
  return LazyDatabase(() async {
    await applyWorkaroundToOpenSqlCipherOnOldAndroidVersions();
    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, fileName));
    return NativeDatabase.createInBackground(
      file,
      setup: (rawDb) {
        // SQLCipher reads the key via PRAGMA before any other statement;
        // a plain-SQLite read of an encrypted file fails closed (NFR-07).
        rawDb.execute("PRAGMA key = '${_escapeForPragma(encryptionKey)}';");
        // Per-answer durability survives a sudden power loss (NFR-01)
        // without the latency hit of the default rollback journal.
        rawDb.execute('PRAGMA journal_mode = WAL;');
        rawDb.execute('PRAGMA synchronous = FULL;');
        rawDb.execute('PRAGMA foreign_keys = ON;');
      },
    );
  });
}

String _escapeForPragma(String key) => key.replaceAll("'", "''");
