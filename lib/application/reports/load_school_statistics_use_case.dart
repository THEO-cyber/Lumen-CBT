import 'package:equatable/equatable.dart';

import 'package:lumen/domain/entities/exam_result.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/academic_repository.dart';
import 'package:lumen/domain/repositories/exam_repository.dart';
import 'package:lumen/domain/repositories/result_repository.dart';
import 'package:lumen/domain/repositories/student_repository.dart';
import 'package:lumen/domain/repositories/user_repository.dart';

/// One class's aggregate standing across every recorded result.
class ClassPerformance extends Equatable {
  const ClassPerformance({
    required this.classId,
    required this.className,
    required this.studentCount,
    required this.resultCount,
    required this.averagePercentage,
    required this.passRate,
  });

  final String classId;
  final String className;
  final int studentCount;
  final int resultCount;
  final double averagePercentage;
  final double passRate;

  @override
  List<Object?> get props => [classId, className, studentCount, resultCount, averagePercentage, passRate];
}

/// One subject's aggregate standing, derived from CBT exam results only
/// (an uploaded result has no `examId`/subject to attribute it to).
class SubjectPerformance extends Equatable {
  const SubjectPerformance({
    required this.subjectId,
    required this.subjectName,
    required this.resultCount,
    required this.averagePercentage,
    required this.passRate,
  });

  final String subjectId;
  final String subjectName;
  final int resultCount;
  final double averagePercentage;
  final double passRate;

  @override
  List<Object?> get props => [subjectId, subjectName, resultCount, averagePercentage, passRate];
}

/// How many results fall in a percentage band, e.g. "80-100%": 12.
class ScoreBand extends Equatable {
  const ScoreBand({required this.label, required this.count});

  final String label;
  final int count;

  @override
  List<Object?> get props => [label, count];
}

/// One student's average percentage across every recorded result, for a
/// school- or subject-wide leaderboard (distinct from the gamification
/// Hall of Fame, which is class-scoped and released-results-only).
class TopPerformer extends Equatable {
  const TopPerformer({
    required this.studentId,
    required this.fullName,
    required this.className,
    required this.averagePercentage,
    required this.resultCount,
  });

  final String studentId;
  final String fullName;
  final String className;
  final double averagePercentage;
  final int resultCount;

  @override
  List<Object?> get props => [studentId, fullName, className, averagePercentage, resultCount];
}

class SchoolStatistics extends Equatable {
  const SchoolStatistics({
    required this.totalStudents,
    required this.totalTeachers,
    required this.totalClasses,
    required this.totalExams,
    required this.totalResults,
    required this.overallAveragePercentage,
    required this.overallPassRate,
    required this.classBreakdown,
    required this.subjectBreakdown,
    required this.scoreDistribution,
    required this.topPerformers,
  });

  final int totalStudents;
  final int totalTeachers;
  final int totalClasses;
  final int totalExams;
  final int totalResults;
  final double overallAveragePercentage;
  final double overallPassRate;
  final List<ClassPerformance> classBreakdown;
  final List<SubjectPerformance> subjectBreakdown;
  final List<ScoreBand> scoreDistribution;
  final List<TopPerformer> topPerformers;

  @override
  List<Object?> get props => [
        totalStudents,
        totalTeachers,
        totalClasses,
        totalExams,
        totalResults,
        overallAveragePercentage,
        overallPassRate,
        classBreakdown,
        subjectBreakdown,
        scoreDistribution,
        topPerformers,
      ];
}

/// Aggregates results and performance across the whole school
/// (SuperAdmin) or across one teacher's own subjects
/// ([allowedSubjectIds]), for the dashboards and the dedicated
/// Statistics page. Read-only: every figure here is derived fresh from
/// [ResultRepository.listAll] and friends, nothing is cached or stored.
class LoadSchoolStatisticsUseCase {
  LoadSchoolStatisticsUseCase({
    required StudentRepository studentRepository,
    required ResultRepository resultRepository,
    required ExamRepository examRepository,
    required AcademicRepository academicRepository,
    required UserRepository userRepository,
  })  : _students = studentRepository,
        _results = resultRepository,
        _exams = examRepository,
        _academic = academicRepository,
        _users = userRepository;

  final StudentRepository _students;
  final ResultRepository _results;
  final ExamRepository _exams;
  final AcademicRepository _academic;
  final UserRepository _users;

  static const _bands = [(0, 39), (40, 59), (60, 69), (70, 79), (80, 100)];

  Future<SchoolStatistics> call({Set<String>? allowedSubjectIds}) async {
    final students = await _students.listAll();
    final teachers = await _users.listByRole(UserRole.teacher);
    final classes = await _academic.listClasses();
    final subjects = await _academic.listSubjects();
    final allExams = await _exams.listAll();
    final allResults = await _results.listAll();

    final exams = allowedSubjectIds == null
        ? allExams
        : allExams.where((e) => allowedSubjectIds.contains(e.subjectId)).toList();
    final examById = {for (final e in exams) e.id: e};
    final results = allowedSubjectIds == null
        ? allResults
        : allResults.where((r) => r.examId != null && examById.containsKey(r.examId)).toList();

    final studentById = {for (final s in students) s.user.id: s};
    final classNameById = {for (final c in classes) c.id: c.name};
    final subjectNameById = {for (final s in subjects) s.id: s.name};

    final overallAverage = _average(results);
    final overallPassRate = _passRate(results);

    final byClass = <String, List<ExamResult>>{};
    for (final r in results) {
      final classId = studentById[r.studentId]?.profile.classId;
      if (classId == null) continue;
      byClass.putIfAbsent(classId, () => []).add(r);
    }
    final classBreakdown = byClass.entries
        .map((e) => ClassPerformance(
              classId: e.key,
              className: classNameById[e.key] ?? e.key,
              studentCount: students.where((s) => s.profile.classId == e.key).length,
              resultCount: e.value.length,
              averagePercentage: _average(e.value),
              passRate: _passRate(e.value),
            ))
        .toList()
      ..sort((a, b) => b.averagePercentage.compareTo(a.averagePercentage));

    final bySubject = <String, List<ExamResult>>{};
    for (final r in results) {
      final exam = r.examId == null ? null : examById[r.examId];
      if (exam == null) continue;
      bySubject.putIfAbsent(exam.subjectId, () => []).add(r);
    }
    final subjectBreakdown = bySubject.entries
        .map((e) => SubjectPerformance(
              subjectId: e.key,
              subjectName: subjectNameById[e.key] ?? e.key,
              resultCount: e.value.length,
              averagePercentage: _average(e.value),
              passRate: _passRate(e.value),
            ))
        .toList()
      ..sort((a, b) => b.averagePercentage.compareTo(a.averagePercentage));

    final scoreDistribution = _bands
        .map((band) => ScoreBand(
              label: '${band.$1}-${band.$2}%',
              count: results.where((r) => r.percentage >= band.$1 && r.percentage <= band.$2).length,
            ))
        .toList();

    final byStudent = <String, List<ExamResult>>{};
    for (final r in results) {
      byStudent.putIfAbsent(r.studentId, () => []).add(r);
    }
    final topPerformers = byStudent.entries
        .map((e) {
          final student = studentById[e.key];
          if (student == null) return null;
          return TopPerformer(
            studentId: e.key,
            fullName: student.user.fullName,
            className: classNameById[student.profile.classId] ?? '',
            averagePercentage: _average(e.value),
            resultCount: e.value.length,
          );
        })
        .whereType<TopPerformer>()
        .toList()
      ..sort((a, b) => b.averagePercentage.compareTo(a.averagePercentage));

    return SchoolStatistics(
      totalStudents: allowedSubjectIds == null ? students.length : byStudent.length,
      totalTeachers: teachers.length,
      totalClasses: classes.length,
      totalExams: exams.length,
      totalResults: results.length,
      overallAveragePercentage: overallAverage,
      overallPassRate: overallPassRate,
      classBreakdown: classBreakdown,
      subjectBreakdown: subjectBreakdown,
      scoreDistribution: scoreDistribution,
      topPerformers: topPerformers.take(10).toList(),
    );
  }

  double _average(List<ExamResult> results) =>
      results.isEmpty ? 0.0 : results.map((r) => r.percentage).reduce((a, b) => a + b) / results.length;

  double _passRate(List<ExamResult> results) =>
      results.isEmpty ? 0.0 : results.where((r) => r.isPass).length / results.length;
}
