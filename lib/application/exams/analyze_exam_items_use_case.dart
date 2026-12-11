import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import 'package:lumen/core/failures.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/entities/attempt.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/attempt_repository.dart';
import 'package:lumen/domain/repositories/exam_repository.dart';
import 'package:lumen/domain/repositories/result_repository.dart';

/// Difficulty/discrimination statistics for one exam question, across
/// every assigned student with at least a provisional [ExamResult].
///
/// [difficultyIndex] is the average fraction of available marks students
/// earned on this item (the conventional "facility index" P, in `[0, 1]`
/// - higher means easier). [discriminationIndex] contrasts the top and
/// bottom 27% of students by overall exam percentage (the classic
/// upper-lower group method), using each group's average score fraction
/// on this item rather than a strict right/wrong count so it stays
/// meaningful for partial-credit item types (multiSelect, matching); it
/// ranges over `[-1, 1]` and is null when there are too few graded
/// attempts (fewer than two) to form two groups. A well-performing item
/// discriminates positively (students who did well overall also tended to
/// get it right); a negative value flags an item worth reviewing.
class QuestionItemStats extends Equatable {
  const QuestionItemStats({
    required this.questionId,
    required this.order,
    required this.stem,
    required this.type,
    required this.maxMarks,
    required this.respondedCount,
    required this.difficultyIndex,
    required this.discriminationIndex,
  });

  final String questionId;
  final int order;
  final String stem;
  final QuestionType type;
  final double maxMarks;
  final int respondedCount;
  final double? difficultyIndex;
  final double? discriminationIndex;

  @override
  List<Object?> get props => [
        questionId,
        order,
        stem,
        type,
        maxMarks,
        respondedCount,
        difficultyIndex,
        discriminationIndex,
      ];
}

class ExamItemAnalysis extends Equatable {
  const ExamItemAnalysis({
    required this.examId,
    required this.gradedAttemptCount,
    required this.items,
  });

  final String examId;
  final int gradedAttemptCount;
  final List<QuestionItemStats> items;

  @override
  List<Object?> get props => [examId, gradedAttemptCount, items];
}

/// Computes per-question item analysis for a published exam (deferred
/// analytics item from the SRS's item-analysis requirement). Only
/// students whose latest attempt has at least a provisional [ExamResult]
/// contribute - an attempt that was never submitted carries no signal.
class AnalyzeExamItemsUseCase {
  AnalyzeExamItemsUseCase({
    required ExamRepository examRepository,
    required AttemptRepository attemptRepository,
    required ResultRepository resultRepository,
  })  : _exams = examRepository,
        _attempts = attemptRepository,
        _results = resultRepository;

  final ExamRepository _exams;
  final AttemptRepository _attempts;
  final ResultRepository _results;

  Future<Result<ExamItemAnalysis>> call({required String examId}) async {
    final exam = await _exams.findById(examId);
    if (exam == null) {
      return const Result.err(NotFoundFailure('Exam not found'));
    }

    final examQuestions = (await _exams.listExamQuestions(examId))
      ..sort((a, b) => a.order.compareTo(b.order));
    final studentIds = await _exams.listAssignedStudentIds(examId);

    final records = <_StudentRecord>[];
    for (final studentId in studentIds) {
      final attempt = await _attempts.findLatestForExamAndStudent(examId, studentId);
      if (attempt == null) continue;
      final result = await _results.findByAttemptId(attempt.id);
      if (result == null) continue;
      final answers = await _attempts.listAnswers(attempt.id);
      records.add(_StudentRecord(
        percentage: result.percentage,
        answersByQuestion: {for (final a in answers) a.questionId: a},
      ));
    }

    final sortedByScore = [...records]..sort((a, b) => b.percentage.compareTo(a.percentage));
    final groupSize = records.length < 2 ? 0 : math.max(1, (records.length * 0.27).round());
    final upperGroup = groupSize == 0 ? const <_StudentRecord>[] : sortedByScore.take(groupSize).toList();
    final lowerGroup =
        groupSize == 0 ? const <_StudentRecord>[] : sortedByScore.sublist(sortedByScore.length - groupSize);

    final items = <QuestionItemStats>[];
    for (final eq in examQuestions) {
      final question = eq.snapshot;
      if (question == null) {
        return const Result.err(
          UnexpectedFailure('A published exam question is missing its frozen snapshot'),
        );
      }
      final maxMarks = eq.marksFor(question);

      final fractions = _fractionsFor(records, eq.questionId, maxMarks);
      final difficultyIndex =
          fractions.isEmpty ? null : fractions.reduce((a, b) => a + b) / fractions.length;

      double? discriminationIndex;
      final upperFractions = _fractionsFor(upperGroup, eq.questionId, maxMarks);
      final lowerFractions = _fractionsFor(lowerGroup, eq.questionId, maxMarks);
      if (upperFractions.isNotEmpty && lowerFractions.isNotEmpty) {
        final upperAvg = upperFractions.reduce((a, b) => a + b) / upperFractions.length;
        final lowerAvg = lowerFractions.reduce((a, b) => a + b) / lowerFractions.length;
        discriminationIndex = upperAvg - lowerAvg;
      }

      items.add(QuestionItemStats(
        questionId: eq.questionId,
        order: eq.order,
        stem: question.stem,
        type: question.type,
        maxMarks: maxMarks,
        respondedCount: fractions.length,
        difficultyIndex: difficultyIndex,
        discriminationIndex: discriminationIndex,
      ));
    }

    return Result.ok(ExamItemAnalysis(
      examId: examId,
      gradedAttemptCount: records.length,
      items: items,
    ));
  }

  List<double> _fractionsFor(List<_StudentRecord> group, String questionId, double maxMarks) {
    final fractions = <double>[];
    for (final record in group) {
      final answer = record.answersByQuestion[questionId];
      if (answer == null || answer.response.isBlank || answer.marksAwarded == null) continue;
      fractions.add(maxMarks <= 0 ? 0.0 : (answer.marksAwarded! / maxMarks).clamp(0.0, 1.0));
    }
    return fractions;
  }
}

class _StudentRecord {
  _StudentRecord({required this.percentage, required this.answersByQuestion});
  final double percentage;
  final Map<String, Answer> answersByQuestion;
}
