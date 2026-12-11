import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/domain/repositories/academic_repository.dart';
import 'package:lumen/domain/repositories/attempt_repository.dart';
import 'package:lumen/domain/repositories/audit_log_repository.dart';
import 'package:lumen/domain/repositories/exam_repository.dart';
import 'package:lumen/domain/repositories/question_repository.dart';
import 'package:lumen/domain/repositories/result_repository.dart';
import 'package:lumen/domain/repositories/school_repository.dart';
import 'package:lumen/domain/repositories/student_repository.dart';
import 'package:lumen/domain/repositories/user_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_academic_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_attempt_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_audit_log_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_exam_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_question_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_result_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_school_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_student_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_user_repository.dart';
import 'package:lumen/presentation/providers/core_providers.dart';

/// One provider per repository interface, each backed by its Drift
/// implementation. Screens and controllers depend on the interface type
/// (never the `Drift...` class directly), keeping the presentation layer
/// swappable onto a future networked backend.
final schoolRepositoryProvider = Provider<SchoolRepository>(
  (ref) => DriftSchoolRepository(ref.watch(appDatabaseProvider), deviceId: ref.watch(deviceIdProvider)),
);

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => DriftUserRepository(ref.watch(appDatabaseProvider), deviceId: ref.watch(deviceIdProvider)),
);

final studentRepositoryProvider = Provider<StudentRepository>(
  (ref) => DriftStudentRepository(ref.watch(appDatabaseProvider), deviceId: ref.watch(deviceIdProvider)),
);

final academicRepositoryProvider = Provider<AcademicRepository>(
  (ref) => DriftAcademicRepository(ref.watch(appDatabaseProvider), deviceId: ref.watch(deviceIdProvider)),
);

final questionRepositoryProvider = Provider<QuestionRepository>(
  (ref) => DriftQuestionRepository(ref.watch(appDatabaseProvider), deviceId: ref.watch(deviceIdProvider)),
);

final examRepositoryProvider = Provider<ExamRepository>(
  (ref) => DriftExamRepository(ref.watch(appDatabaseProvider), deviceId: ref.watch(deviceIdProvider)),
);

final attemptRepositoryProvider = Provider<AttemptRepository>(
  (ref) => DriftAttemptRepository(ref.watch(appDatabaseProvider), deviceId: ref.watch(deviceIdProvider)),
);

final resultRepositoryProvider = Provider<ResultRepository>(
  (ref) => DriftResultRepository(ref.watch(appDatabaseProvider), deviceId: ref.watch(deviceIdProvider)),
);

final auditLogRepositoryProvider = Provider<AuditLogRepository>(
  (ref) => DriftAuditLogRepository(ref.watch(appDatabaseProvider)),
);
