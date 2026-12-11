import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/infrastructure/db/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.memory());
  tearDown(() => db.close());

  test('schema creates and a school row round-trips', () async {
    final now = DateTime.utc(2026, 1, 1);
    await db.into(db.schools).insert(SchoolsCompanion.insert(
          id: 'school-1',
          name: 'Lumen Demo School',
          gradeScaleId: 'gce-a-u',
          createdAt: now,
          updatedAt: now,
          originDeviceId: 'device-1',
        ));

    final rows = await db.select(db.schools).get();
    expect(rows, hasLength(1));
    expect(rows.single.name, 'Lumen Demo School');
    expect(rows.single.locale, 'en'); // default applied
  });

  test('a valid students -> classes foreign-key graph inserts cleanly', () async {
    final now = DateTime.utc(2026, 1, 1);
    await db.into(db.academicSessions).insert(AcademicSessionsCompanion.insert(
          id: 'session-1',
          name: '2025/2026',
          createdAt: now,
          updatedAt: now,
          originDeviceId: 'device-1',
        ));
    await db.into(db.schoolClasses).insert(SchoolClassesCompanion.insert(
          id: 'class-1',
          name: 'Form 4A',
          level: 'Form 4',
          sessionId: 'session-1',
          createdAt: now,
          updatedAt: now,
          originDeviceId: 'device-1',
        ));
    await db.into(db.users).insert(UsersCompanion.insert(
          id: 'user-1',
          role: 'student',
          username: 'LMN-F4A-7K3M',
          passwordHash: 'unused',
          fullName: 'Ada Lovelace',
          createdAt: now,
          updatedAt: now,
          originDeviceId: 'device-1',
        ));
    await db.into(db.studentProfiles).insert(StudentProfilesCompanion.insert(
          id: 'profile-1',
          userId: 'user-1',
          examNumber: 'LMN-F4A-7K3M',
          pinHash: 'hashed-pin',
          classId: 'class-1',
          createdAt: now,
          updatedAt: now,
          originDeviceId: 'device-1',
        ));

    final profiles = await db.select(db.studentProfiles).get();
    expect(profiles, hasLength(1));
    expect(profiles.single.classId, 'class-1');
  });

  test('a student profile referencing a non-existent class is rejected', () async {
    final now = DateTime.utc(2026, 1, 1);
    await db.into(db.users).insert(UsersCompanion.insert(
          id: 'user-1',
          role: 'student',
          username: 'LMN-F4A-7K3M',
          passwordHash: 'unused',
          fullName: 'Ada Lovelace',
          createdAt: now,
          updatedAt: now,
          originDeviceId: 'device-1',
        ));

    await expectLater(
      db.into(db.studentProfiles).insert(StudentProfilesCompanion.insert(
            id: 'profile-1',
            userId: 'user-1',
            examNumber: 'LMN-F4A-7K3M',
            pinHash: 'hashed-pin',
            classId: 'does-not-exist',
            createdAt: now,
            updatedAt: now,
            originDeviceId: 'device-1',
          )),
      throwsA(isA<Exception>()),
    );
  });

  test('duplicate (attempt, question) answer violates the unique index',
      () async {
    final now = DateTime.utc(2026, 1, 1);
    await _seedMinimalAttemptGraph(db, now);

    await db.into(db.answers).insert(AnswersCompanion.insert(
          id: 'answer-1',
          attemptId: 'attempt-1',
          questionId: 'question-1',
          questionType: 'singleChoice',
          response: '{}',
          savedAt: now,
          createdAt: now,
          updatedAt: now,
          originDeviceId: 'device-1',
        ));

    expect(
      () => db.into(db.answers).insert(AnswersCompanion.insert(
            id: 'answer-2',
            attemptId: 'attempt-1',
            questionId: 'question-1',
            questionType: 'singleChoice',
            response: '{}',
            savedAt: now,
            createdAt: now,
            updatedAt: now,
            originDeviceId: 'device-1',
          )),
      throwsA(isA<Exception>()),
    );
  });
}

Future<void> _seedMinimalAttemptGraph(AppDatabase db, DateTime now) async {
  await db.into(db.academicSessions).insert(AcademicSessionsCompanion.insert(
        id: 'session-1',
        name: '2025/2026',
        createdAt: now,
        updatedAt: now,
        originDeviceId: 'device-1',
      ));
  await db.into(db.schoolClasses).insert(SchoolClassesCompanion.insert(
        id: 'class-1',
        name: 'Form 4A',
        level: 'Form 4',
        sessionId: 'session-1',
        createdAt: now,
        updatedAt: now,
        originDeviceId: 'device-1',
      ));
  await db.into(db.subjects).insert(SubjectsCompanion.insert(
        id: 'subject-1',
        name: 'Mathematics',
        code: 'MATH',
        createdAt: now,
        updatedAt: now,
        originDeviceId: 'device-1',
      ));
  await db.into(db.users).insert(UsersCompanion.insert(
        id: 'student-1',
        role: 'student',
        username: 'LMN-F4A-7K3M',
        passwordHash: 'unused',
        fullName: 'Ada Lovelace',
        createdAt: now,
        updatedAt: now,
        originDeviceId: 'device-1',
      ));
  await db.into(db.questions).insert(QuestionsCompanion.insert(
        id: 'question-1',
        subjectId: 'subject-1',
        type: 'singleChoice',
        stem: '2 + 2 = ?',
        marks: 1,
        difficulty: 'easy',
        createdAt: now,
        updatedAt: now,
        originDeviceId: 'device-1',
      ));
  await db.into(db.exams).insert(ExamsCompanion.insert(
        id: 'exam-1',
        title: 'Mid Term',
        subjectId: 'subject-1',
        classId: 'class-1',
        durationMin: 30,
        windowOpen: now,
        windowClose: now.add(const Duration(days: 1)),
        passMark: 50,
        numberOfQuestions: 1,
        createdAt: now,
        updatedAt: now,
        originDeviceId: 'device-1',
      ));
  await db.into(db.attempts).insert(AttemptsCompanion.insert(
        id: 'attempt-1',
        examId: 'exam-1',
        studentId: 'student-1',
        status: 'inProgress',
        startedAt: now,
        deadlineAt: now.add(const Duration(minutes: 30)),
        questionOrder: '["question-1"]',
        createdAt: now,
        updatedAt: now,
        originDeviceId: 'device-1',
      ));
}
