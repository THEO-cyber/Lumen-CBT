import 'package:lumen/core/id_generator.dart';
import 'package:lumen/core/security/password_hasher.dart';
import 'package:lumen/domain/repositories/academic_repository.dart';
import 'package:lumen/domain/repositories/attempt_repository.dart';
import 'package:lumen/domain/repositories/audit_log_repository.dart';
import 'package:lumen/domain/repositories/exam_repository.dart';
import 'package:lumen/domain/repositories/question_repository.dart';
import 'package:lumen/domain/repositories/result_repository.dart';
import 'package:lumen/domain/repositories/school_repository.dart';
import 'package:lumen/domain/repositories/student_repository.dart';
import 'package:lumen/domain/repositories/user_repository.dart';
import 'package:lumen/infrastructure/db/app_database.dart';
import 'package:lumen/infrastructure/repositories/drift_academic_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_attempt_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_audit_log_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_exam_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_question_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_result_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_school_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_student_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_user_repository.dart';

/// Wires an in-memory [AppDatabase] to every repository implementation, so
/// use-case tests get real transactional behaviour without touching disk.
class TestContainer {
  TestContainer({this.deviceId = 'test-device'})
      : db = AppDatabase.memory(),
        idGenerator = const UuidV7Generator(),
        passwordHasher = PasswordHasher(memoryKib: 512, iterations: 1) {
    schoolRepository = DriftSchoolRepository(db, deviceId: deviceId);
    userRepository = DriftUserRepository(db, deviceId: deviceId);
    studentRepository = DriftStudentRepository(db, deviceId: deviceId);
    academicRepository = DriftAcademicRepository(db, deviceId: deviceId);
    questionRepository = DriftQuestionRepository(db, deviceId: deviceId);
    examRepository = DriftExamRepository(db, deviceId: deviceId);
    attemptRepository = DriftAttemptRepository(db, deviceId: deviceId);
    resultRepository = DriftResultRepository(db, deviceId: deviceId);
    auditLogRepository = DriftAuditLogRepository(db);
  }

  final AppDatabase db;
  final String deviceId;
  final IdGenerator idGenerator;
  final PasswordHasher passwordHasher;

  late final SchoolRepository schoolRepository;
  late final UserRepository userRepository;
  late final StudentRepository studentRepository;
  late final AcademicRepository academicRepository;
  late final QuestionRepository questionRepository;
  late final ExamRepository examRepository;
  late final AttemptRepository attemptRepository;
  late final ResultRepository resultRepository;
  late final AuditLogRepository auditLogRepository;

  Future<void> close() => db.close();
}
