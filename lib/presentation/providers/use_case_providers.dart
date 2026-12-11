import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/application/academic/assign_teacher_subject_use_case.dart';
import 'package:lumen/application/academic/create_class_use_case.dart';
import 'package:lumen/application/academic/create_subject_use_case.dart';
import 'package:lumen/application/academic/create_teacher_use_case.dart';
import 'package:lumen/application/academic/create_topic_use_case.dart';
import 'package:lumen/application/attempts/auto_submit_expired_attempts_use_case.dart';
import 'package:lumen/application/documents/build_login_slips_pdf_use_case.dart';
import 'package:lumen/application/documents/build_result_slips_pdf_use_case.dart';
import 'package:lumen/application/attempts/determine_student_destination_use_case.dart';
import 'package:lumen/application/attempts/force_submit_attempt_use_case.dart';
import 'package:lumen/application/attempts/grade_attempt_use_case.dart';
import 'package:lumen/application/attempts/grant_extra_time_use_case.dart';
import 'package:lumen/application/attempts/load_attempt_session_use_case.dart';
import 'package:lumen/application/attempts/load_result_details_use_case.dart';
import 'package:lumen/application/attempts/mark_essay_answer_use_case.dart';
import 'package:lumen/application/attempts/record_focus_loss_use_case.dart';
import 'package:lumen/application/attempts/release_result_use_case.dart';
import 'package:lumen/application/attempts/reopen_attempt_use_case.dart';
import 'package:lumen/application/attempts/save_answer_use_case.dart';
import 'package:lumen/application/attempts/start_attempt_use_case.dart';
import 'package:lumen/application/attempts/submit_attempt_use_case.dart';
import 'package:lumen/application/auth/change_password_use_case.dart';
import 'package:lumen/application/auth/setup_super_admin_use_case.dart';
import 'package:lumen/application/auth/staff_login_use_case.dart';
import 'package:lumen/application/auth/student_login_use_case.dart';
import 'package:lumen/application/exams/analyze_exam_items_use_case.dart';
import 'package:lumen/application/exams/assign_students_use_case.dart';
import 'package:lumen/application/exams/create_exam_use_case.dart';
import 'package:lumen/application/exams/load_exam_attempts_overview_use_case.dart';
import 'package:lumen/application/exams/publish_exam_use_case.dart';
import 'package:lumen/application/exams/refresh_exam_window_statuses_use_case.dart';
import 'package:lumen/application/gamification/load_hall_of_fame_use_case.dart';
import 'package:lumen/application/gamification/load_student_gamification_use_case.dart';
import 'package:lumen/application/questions/create_question_use_case.dart';
import 'package:lumen/application/questions/import_questions_csv_use_case.dart';
import 'package:lumen/application/questions/update_question_use_case.dart';
import 'package:lumen/application/reports/load_school_statistics_use_case.dart';
import 'package:lumen/application/results/import_results_csv_use_case.dart';
import 'package:lumen/application/students/generate_student_logins_use_case.dart';
import 'package:lumen/application/students/parse_student_csv_use_case.dart';
import 'package:lumen/application/students/regenerate_exam_login_codes_use_case.dart';
import 'package:lumen/presentation/providers/core_providers.dart';
import 'package:lumen/presentation/providers/pdf_fonts_provider.dart';
import 'package:lumen/presentation/providers/repository_providers.dart';

// --- Auth ---

final setupSuperAdminUseCaseProvider = Provider(
  (ref) => SetupSuperAdminUseCase(
    userRepository: ref.watch(userRepositoryProvider),
    schoolRepository: ref.watch(schoolRepositoryProvider),
    passwordHasher: ref.watch(passwordHasherProvider),
    idGenerator: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
  ),
);

final staffLoginUseCaseProvider = Provider(
  (ref) => StaffLoginUseCase(
    userRepository: ref.watch(userRepositoryProvider),
    passwordHasher: ref.watch(passwordHasherProvider),
    clock: ref.watch(clockProvider),
  ),
);

final studentLoginUseCaseProvider = Provider(
  (ref) => StudentLoginUseCase(
    studentRepository: ref.watch(studentRepositoryProvider),
    userRepository: ref.watch(userRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final changePasswordUseCaseProvider = Provider(
  (ref) => ChangePasswordUseCase(
    userRepository: ref.watch(userRepositoryProvider),
    passwordHasher: ref.watch(passwordHasherProvider),
    clock: ref.watch(clockProvider),
  ),
);

// --- Documents (PDF) ---

final buildLoginSlipsPdfUseCaseProvider = Provider(
  (ref) => BuildLoginSlipsPdfUseCase(
    schoolRepository: ref.watch(schoolRepositoryProvider),
    regularFont: ref.watch(pdfFontsProvider).regular,
    boldFont: ref.watch(pdfFontsProvider).bold,
  ),
);

final buildResultSlipsPdfUseCaseProvider = Provider(
  (ref) => BuildResultSlipsPdfUseCase(
    schoolRepository: ref.watch(schoolRepositoryProvider),
    regularFont: ref.watch(pdfFontsProvider).regular,
    boldFont: ref.watch(pdfFontsProvider).bold,
  ),
);

// --- Students ---

final generateStudentLoginsUseCaseProvider = Provider(
  (ref) => GenerateStudentLoginsUseCase(
    studentRepository: ref.watch(studentRepositoryProvider),
    academicRepository: ref.watch(academicRepositoryProvider),
    passwordHasher: ref.watch(passwordHasherProvider),
    idGenerator: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
  ),
);

final regenerateExamLoginCodesUseCaseProvider = Provider(
  (ref) => RegenerateExamLoginCodesUseCase(
    studentRepository: ref.watch(studentRepositoryProvider),
    academicRepository: ref.watch(academicRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final parseStudentCsvUseCaseProvider = Provider(
  (ref) => ParseStudentCsvUseCase(academicRepository: ref.watch(academicRepositoryProvider)),
);

// --- Academic structure ---

final createClassUseCaseProvider = Provider(
  (ref) => CreateClassUseCase(
    academicRepository: ref.watch(academicRepositoryProvider),
    schoolRepository: ref.watch(schoolRepositoryProvider),
  ),
);

final createSubjectUseCaseProvider = Provider(
  (ref) => CreateSubjectUseCase(academicRepository: ref.watch(academicRepositoryProvider)),
);

final createTopicUseCaseProvider = Provider(
  (ref) => CreateTopicUseCase(academicRepository: ref.watch(academicRepositoryProvider)),
);

final assignTeacherSubjectUseCaseProvider = Provider(
  (ref) => AssignTeacherSubjectUseCase(
    academicRepository: ref.watch(academicRepositoryProvider),
    userRepository: ref.watch(userRepositoryProvider),
  ),
);

final createTeacherUseCaseProvider = Provider(
  (ref) => CreateTeacherUseCase(
    userRepository: ref.watch(userRepositoryProvider),
    passwordHasher: ref.watch(passwordHasherProvider),
    idGenerator: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
  ),
);

// --- Question bank ---

final createQuestionUseCaseProvider = Provider(
  (ref) => CreateQuestionUseCase(questionRepository: ref.watch(questionRepositoryProvider)),
);

final updateQuestionUseCaseProvider = Provider(
  (ref) => UpdateQuestionUseCase(questionRepository: ref.watch(questionRepositoryProvider)),
);

final importQuestionsCsvUseCaseProvider = Provider(
  (ref) => ImportQuestionsCsvUseCase(
    questionRepository: ref.watch(questionRepositoryProvider),
    academicRepository: ref.watch(academicRepositoryProvider),
    idGenerator: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
  ),
);

final importResultsCsvUseCaseProvider = Provider(
  (ref) => ImportResultsCsvUseCase(
    studentRepository: ref.watch(studentRepositoryProvider),
    resultRepository: ref.watch(resultRepositoryProvider),
    schoolRepository: ref.watch(schoolRepositoryProvider),
    idGenerator: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
  ),
);

// --- Exam authoring ---

final createExamUseCaseProvider = Provider(
  (ref) => CreateExamUseCase(
    examRepository: ref.watch(examRepositoryProvider),
    questionRepository: ref.watch(questionRepositoryProvider),
    idGenerator: ref.watch(idGeneratorProvider),
  ),
);

final publishExamUseCaseProvider = Provider(
  (ref) => PublishExamUseCase(
    examRepository: ref.watch(examRepositoryProvider),
    questionRepository: ref.watch(questionRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final assignStudentsToExamUseCaseProvider = Provider(
  (ref) => AssignStudentsToExamUseCase(examRepository: ref.watch(examRepositoryProvider)),
);

final refreshExamWindowStatusesUseCaseProvider = Provider(
  (ref) => RefreshExamWindowStatusesUseCase(
    examRepository: ref.watch(examRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final loadExamAttemptsOverviewUseCaseProvider = Provider(
  (ref) => LoadExamAttemptsOverviewUseCase(
    examRepository: ref.watch(examRepositoryProvider),
    attemptRepository: ref.watch(attemptRepositoryProvider),
    resultRepository: ref.watch(resultRepositoryProvider),
    studentRepository: ref.watch(studentRepositoryProvider),
  ),
);

final analyzeExamItemsUseCaseProvider = Provider(
  (ref) => AnalyzeExamItemsUseCase(
    examRepository: ref.watch(examRepositoryProvider),
    attemptRepository: ref.watch(attemptRepositoryProvider),
    resultRepository: ref.watch(resultRepositoryProvider),
  ),
);

// --- Gamification ---

final loadStudentGamificationUseCaseProvider = Provider(
  (ref) => LoadStudentGamificationUseCase(resultRepository: ref.watch(resultRepositoryProvider)),
);

final loadHallOfFameUseCaseProvider = Provider(
  (ref) => LoadHallOfFameUseCase(
    studentRepository: ref.watch(studentRepositoryProvider),
    resultRepository: ref.watch(resultRepositoryProvider),
  ),
);

// --- Reports ---

final loadSchoolStatisticsUseCaseProvider = Provider(
  (ref) => LoadSchoolStatisticsUseCase(
    studentRepository: ref.watch(studentRepositoryProvider),
    resultRepository: ref.watch(resultRepositoryProvider),
    examRepository: ref.watch(examRepositoryProvider),
    academicRepository: ref.watch(academicRepositoryProvider),
    userRepository: ref.watch(userRepositoryProvider),
  ),
);

// --- Attempt lifecycle ---
//
// GradeAttemptUseCase is shared by every submit path, so it is built once
// here rather than re-constructed inline by each dependent provider.

final gradeAttemptUseCaseProvider = Provider(
  (ref) => GradeAttemptUseCase(
    attemptRepository: ref.watch(attemptRepositoryProvider),
    examRepository: ref.watch(examRepositoryProvider),
    resultRepository: ref.watch(resultRepositoryProvider),
    schoolRepository: ref.watch(schoolRepositoryProvider),
    idGenerator: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
  ),
);

final startAttemptUseCaseProvider = Provider(
  (ref) => StartAttemptUseCase(
    examRepository: ref.watch(examRepositoryProvider),
    attemptRepository: ref.watch(attemptRepositoryProvider),
    auditLogRepository: ref.watch(auditLogRepositoryProvider),
    idGenerator: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
    deviceId: ref.watch(deviceIdProvider),
  ),
);

final saveAnswerUseCaseProvider = Provider(
  (ref) => SaveAnswerUseCase(
    attemptRepository: ref.watch(attemptRepositoryProvider),
    idGenerator: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
  ),
);

final submitAttemptUseCaseProvider = Provider(
  (ref) => SubmitAttemptUseCase(
    attemptRepository: ref.watch(attemptRepositoryProvider),
    auditLogRepository: ref.watch(auditLogRepositoryProvider),
    gradeAttemptUseCase: ref.watch(gradeAttemptUseCaseProvider),
    idGenerator: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
    deviceId: ref.watch(deviceIdProvider),
  ),
);

final autoSubmitExpiredAttemptsUseCaseProvider = Provider(
  (ref) => AutoSubmitExpiredAttemptsUseCase(
    attemptRepository: ref.watch(attemptRepositoryProvider),
    auditLogRepository: ref.watch(auditLogRepositoryProvider),
    gradeAttemptUseCase: ref.watch(gradeAttemptUseCaseProvider),
    idGenerator: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
    deviceId: ref.watch(deviceIdProvider),
  ),
);

final forceSubmitAttemptUseCaseProvider = Provider(
  (ref) => ForceSubmitAttemptUseCase(
    attemptRepository: ref.watch(attemptRepositoryProvider),
    auditLogRepository: ref.watch(auditLogRepositoryProvider),
    gradeAttemptUseCase: ref.watch(gradeAttemptUseCaseProvider),
    idGenerator: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
    deviceId: ref.watch(deviceIdProvider),
  ),
);

final grantExtraTimeUseCaseProvider = Provider(
  (ref) => GrantExtraTimeUseCase(
    attemptRepository: ref.watch(attemptRepositoryProvider),
    examRepository: ref.watch(examRepositoryProvider),
    auditLogRepository: ref.watch(auditLogRepositoryProvider),
    idGenerator: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
    deviceId: ref.watch(deviceIdProvider),
  ),
);

final reopenAttemptUseCaseProvider = Provider(
  (ref) => ReopenAttemptUseCase(
    attemptRepository: ref.watch(attemptRepositoryProvider),
    examRepository: ref.watch(examRepositoryProvider),
    auditLogRepository: ref.watch(auditLogRepositoryProvider),
    idGenerator: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
    deviceId: ref.watch(deviceIdProvider),
  ),
);

final markEssayAnswerUseCaseProvider = Provider(
  (ref) => MarkEssayAnswerUseCase(
    attemptRepository: ref.watch(attemptRepositoryProvider),
    examRepository: ref.watch(examRepositoryProvider),
    auditLogRepository: ref.watch(auditLogRepositoryProvider),
    gradeAttemptUseCase: ref.watch(gradeAttemptUseCaseProvider),
    idGenerator: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
    deviceId: ref.watch(deviceIdProvider),
  ),
);

final releaseResultUseCaseProvider = Provider(
  (ref) => ReleaseResultUseCase(
    attemptRepository: ref.watch(attemptRepositoryProvider),
    resultRepository: ref.watch(resultRepositoryProvider),
    auditLogRepository: ref.watch(auditLogRepositoryProvider),
    idGenerator: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
    deviceId: ref.watch(deviceIdProvider),
  ),
);

final determineStudentDestinationUseCaseProvider = Provider(
  (ref) => DetermineStudentDestinationUseCase(
    examRepository: ref.watch(examRepositoryProvider),
    attemptRepository: ref.watch(attemptRepositoryProvider),
    resultRepository: ref.watch(resultRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final loadAttemptSessionUseCaseProvider = Provider(
  (ref) => LoadAttemptSessionUseCase(
    examRepository: ref.watch(examRepositoryProvider),
    attemptRepository: ref.watch(attemptRepositoryProvider),
  ),
);

final recordFocusLossUseCaseProvider = Provider(
  (ref) => RecordFocusLossUseCase(attemptRepository: ref.watch(attemptRepositoryProvider)),
);

final loadResultDetailsUseCaseProvider = Provider(
  (ref) => LoadResultDetailsUseCase(
    examRepository: ref.watch(examRepositoryProvider),
    attemptRepository: ref.watch(attemptRepositoryProvider),
  ),
);
