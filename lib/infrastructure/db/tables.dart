import 'package:drift/drift.dart';

/// Shared columns required on every table per section 6: a UUID v7 primary
/// key plus the five columns that make a future online sync safe
/// (`created_at`, `updated_at`, `deleted_at`, `version`, `origin_device_id`).
mixin AuditColumns on Table {
  TextColumn get id => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get originDeviceId => text()();

  @override
  Set<Column> get primaryKey => {id};
}

// Every generated row class below is suffixed `Row` (via @DataClassName)
// so it never collides with the identically-named domain entity in
// `lib/domain/entities/*.dart`; mapping between the two happens explicitly
// in `lib/infrastructure/repositories/*.dart`.

@DataClassName('SchoolRow')
class Schools extends Table with AuditColumns {
  TextColumn get name => text()();
  TextColumn get logoPath => text().nullable()();
  TextColumn get motto => text().nullable()();
  TextColumn get gradeScaleId => text()();
  TextColumn get locale => text().withDefault(const Constant('en'))();
}

@DataClassName('AcademicSessionRow')
class AcademicSessions extends Table with AuditColumns {
  TextColumn get name => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}

/// Stores SuperAdmin, Teacher and Student login accounts alike (section 6).
/// `role`/`status` are persisted as the enum's `.name` string; mapping to
/// the typed enum happens in the repository layer.
@DataClassName('UserRow')
class Users extends Table with AuditColumns {
  TextColumn get role => text()();
  TextColumn get username => text().unique()();
  TextColumn get passwordHash => text()();
  TextColumn get fullName => text()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  IntColumn get failedLogins => integer().withDefault(const Constant(0))();
  DateTimeColumn get lockedUntil => dateTime().nullable()();
  BoolColumn get mustChangePassword =>
      boolean().withDefault(const Constant(false))();
}

/// 1:1 extension of a [Users] row with role == student.
@DataClassName('StudentProfileRow')
class StudentProfiles extends Table with AuditColumns {
  TextColumn get userId => text().unique().references(Users, #id)();
  TextColumn get examNumber => text().unique()();
  TextColumn get pinHash => text()();
  TextColumn get classId => text().references(SchoolClasses, #id)();
  TextColumn get gender => text().nullable()();
  TextColumn get matricule => text().nullable()();
}

@DataClassName('SchoolClassRow')
class SchoolClasses extends Table with AuditColumns {
  TextColumn get name => text()();
  TextColumn get level => text()();
  TextColumn get sessionId => text().references(AcademicSessions, #id)();
}

@DataClassName('SubjectRow')
class Subjects extends Table with AuditColumns {
  TextColumn get name => text()();
  TextColumn get code => text().unique()();
}

@DataClassName('TeacherSubjectRow')
class TeacherSubjects extends Table with AuditColumns {
  TextColumn get teacherId => text().references(Users, #id)();
  TextColumn get subjectId => text().references(Subjects, #id)();
  TextColumn get classId => text().references(SchoolClasses, #id)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {teacherId, subjectId, classId},
      ];
}

@DataClassName('TopicRow')
class Topics extends Table with AuditColumns {
  TextColumn get subjectId => text().references(Subjects, #id)();
  TextColumn get name => text()();
  TextColumn get studyTip => text().nullable()();
}

/// `answer_key` holds a JSON-encoded [AnswerKey] for fillIn/numeric/
/// matching/essay questions; null for choice-based types (section 6).
@DataClassName('QuestionRow')
class Questions extends Table with AuditColumns {
  TextColumn get subjectId => text().references(Subjects, #id)();
  TextColumn get type => text()();
  TextColumn get stem => text()();
  TextColumn get mediaPath => text().nullable()();
  RealColumn get marks => real()();
  TextColumn get difficulty => text()();
  TextColumn get topicId => text().nullable().references(Topics, #id)();
  TextColumn get explanation => text().nullable()();
  TextColumn get answerKey => text().nullable()();
}

@DataClassName('QuestionOptionRow')
class QuestionOptions extends Table with AuditColumns {
  TextColumn get questionId => text().references(Questions, #id)();
  TextColumn get label => text()();
  TextColumn get text_ => text().named('text')();
  BoolColumn get isCorrect => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer()();
  TextColumn get matchGroup => text().nullable()();
}

@DataClassName('ExamRow')
class Exams extends Table with AuditColumns {
  TextColumn get title => text()();
  TextColumn get subjectId => text().references(Subjects, #id)();
  TextColumn get classId => text().references(SchoolClasses, #id)();
  IntColumn get durationMin => integer()();
  DateTimeColumn get windowOpen => dateTime()();
  DateTimeColumn get windowClose => dateTime()();
  TextColumn get instructions => text().nullable()();
  RealColumn get passMark => real()();
  RealColumn get totalMarks => real().nullable()();
  IntColumn get numberOfQuestions => integer()();
  BoolColumn get shuffleQuestions =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get shuffleOptions =>
      boolean().withDefault(const Constant(true))();
  TextColumn get navigationMode =>
      text().withDefault(const Constant('free'))();
  TextColumn get releasePolicy =>
      text().withDefault(const Constant('immediateWithCorrections'))();
  TextColumn get status => text().withDefault(const Constant('draft'))();
  RealColumn get negativeMarkPerWrong => real().nullable()();
}

/// `snapshot` freezes the question content as JSON once the exam is
/// published (FR-EX-11); null while the exam is still a draft.
@DataClassName('ExamQuestionRow')
class ExamQuestions extends Table with AuditColumns {
  TextColumn get examId => text().references(Exams, #id)();
  TextColumn get questionId => text().references(Questions, #id)();
  IntColumn get sortOrder => integer()();
  RealColumn get marksOverride => real().nullable()();
  TextColumn get snapshot => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {examId, questionId},
      ];
}

@DataClassName('ExamAssignmentRow')
class ExamAssignments extends Table with AuditColumns {
  TextColumn get examId => text().references(Exams, #id)();
  TextColumn get studentId => text().references(Users, #id)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {examId, studentId},
      ];
}

/// `question_order` is a JSON array of `exam_questions.id` fixed at
/// creation (section 7.1 step 4) so a resumed attempt sees the same order
/// (FR-TK-07). Uniqueness of "one active attempt per (exam, student)" is
/// enforced transactionally in `StartAttemptUseCase`, not by a DB
/// constraint, because SQLite has no portable partial-unique-index support
/// through drift's declarative table API.
@DataClassName('AttemptRow')
class Attempts extends Table with AuditColumns {
  TextColumn get examId => text().references(Exams, #id)();
  TextColumn get studentId => text().references(Users, #id)();
  TextColumn get status => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get deadlineAt => dateTime()();
  DateTimeColumn get submittedAt => dateTime().nullable()();
  TextColumn get submitType => text().nullable()();
  IntColumn get extraTimeSec => integer().withDefault(const Constant(0))();
  TextColumn get questionOrder => text()();
  IntColumn get focusLossCount => integer().withDefault(const Constant(0))();
  BoolColumn get isPreview => boolean().withDefault(const Constant(false))();
  IntColumn get reopenCount => integer().withDefault(const Constant(0))();
}

@DataClassName('AnswerRow')
class Answers extends Table with AuditColumns {
  TextColumn get attemptId => text().references(Attempts, #id)();
  TextColumn get questionId => text().references(Questions, #id)();

  /// Denormalized from `questions.type` at write time so a stored
  /// response can always be decoded back to the right [QuestionResponse]
  /// subtype without re-reading the question (fillIn and essay responses
  /// would otherwise be indistinguishable JSON shapes).
  TextColumn get questionType => text()();
  TextColumn get response => text()();
  BoolColumn get isFlagged => boolean().withDefault(const Constant(false))();
  DateTimeColumn get savedAt => dateTime()();
  RealColumn get marksAwarded => real().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {attemptId, questionId},
      ];
}

@DataClassName('ExamResultRow')
class ExamResults extends Table with AuditColumns {
  TextColumn get studentId => text().references(Users, #id)();
  TextColumn get examId => text().nullable().references(Exams, #id)();
  TextColumn get attemptId => text().nullable().references(Attempts, #id)();
  RealColumn get score => real()();
  RealColumn get maxScore => real()();
  TextColumn get grade => text()();
  BoolColumn get isPass => boolean()();
  TextColumn get source => text()();
  DateTimeColumn get releasedAt => dateTime().nullable()();
  TextColumn get remark => text().nullable()();
  IntColumn get timeUsedSec => integer()();
}

/// Append-only (section 6.2: "AuditLog ... rows are never hard-deleted").
/// `at`/`deviceId` in the domain entity map onto this table's inherited
/// `createdAt`/`originDeviceId` columns; a dedicated `updatedAt`/`deletedAt`
/// pair would never change for a log row, so they are simply left at their
/// creation-time defaults.
@DataClassName('AuditLogRow')
class AuditLogs extends Table with AuditColumns {
  TextColumn get actorId => text().references(Users, #id)();
  TextColumn get action => text()();
  TextColumn get entity => text()();
  TextColumn get entityId => text()();
  TextColumn get before => text().nullable()();
  TextColumn get after => text().nullable()();
  TextColumn get reason => text().nullable()();
}
