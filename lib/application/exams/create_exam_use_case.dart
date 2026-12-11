import 'dart:math';

import 'package:equatable/equatable.dart';

import 'package:lumen/core/failures.dart';
import 'package:lumen/core/id_generator.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/exam_repository.dart';
import 'package:lumen/domain/repositories/question_repository.dart';

/// FR-EX-06: "optionally draw N questions per topic and difficulty from
/// the bank." The draw happens once, at authoring time, and is shared by
/// every student who sits the exam — only display order is randomised
/// per student later (see [OptionShuffler] and `StartAttemptUseCase`).
class DrawCriterion extends Equatable {
  const DrawCriterion({this.topicId, this.difficulty, required this.count});

  final String? topicId;
  final Difficulty? difficulty;
  final int count;

  @override
  List<Object?> get props => [topicId, difficulty, count];
}

/// FR-EX-05: creates a draft exam and attaches its question set, either
/// chosen by hand ([questionIds]) or drawn at random ([drawCriteria]).
/// Exactly one of the two must be supplied.
class CreateExamUseCase {
  CreateExamUseCase({
    required ExamRepository examRepository,
    required QuestionRepository questionRepository,
    required IdGenerator idGenerator,
    Random? random,
  })  : _exams = examRepository,
        _questions = questionRepository,
        _ids = idGenerator,
        _random = random ?? Random.secure();

  final ExamRepository _exams;
  final QuestionRepository _questions;
  final IdGenerator _ids;
  final Random _random;

  Future<Result<Exam>> call({
    required Exam draftExam,
    List<String>? questionIds,
    List<DrawCriterion>? drawCriteria,
  }) async {
    if (draftExam.status != ExamStatus.draft) {
      return const Result.err(
        ValidationFailure('A new exam must start in the draft state'),
      );
    }
    if (!draftExam.windowOpen.isBefore(draftExam.windowClose)) {
      return const Result.err(
        ValidationFailure('The exam window must open before it closes'),
      );
    }
    if (draftExam.durationMin <= 0) {
      return const Result.err(ValidationFailure('Duration must be positive'));
    }
    final hasManualIds = questionIds != null && questionIds.isNotEmpty;
    final hasDrawCriteria = drawCriteria != null && drawCriteria.isNotEmpty;
    if (hasManualIds == hasDrawCriteria) {
      return const Result.err(ValidationFailure(
        'Provide either questionIds or drawCriteria, not both or neither',
      ));
    }

    final List<String> selectedIds;
    if (hasManualIds) {
      selectedIds = questionIds;
    } else {
      final drawn = <String>[];
      for (final criterion in drawCriteria!) {
        final candidates = await _questions.listBySubject(
          draftExam.subjectId,
          topicId: criterion.topicId,
          difficulty: criterion.difficulty,
        );
        if (candidates.length < criterion.count) {
          return Result.err(ValidationFailure(
            'Not enough questions to draw ${criterion.count} for '
            '${criterion.topicId ?? "any topic"}/${criterion.difficulty?.name ?? "any difficulty"} '
            '(only ${candidates.length} available)',
          ));
        }
        candidates.shuffle(_random);
        drawn.addAll(candidates.take(criterion.count).map((q) => q.id));
      }
      drawn.shuffle(_random);
      selectedIds = drawn;
    }

    final exam = draftExam.numberOfQuestions == selectedIds.length
        ? draftExam
        : draftExam.copyWith();
    await _exams.create(exam);
    await _exams.setQuestions(
      exam.id,
      [
        for (var i = 0; i < selectedIds.length; i++)
          ExamQuestion(id: _ids.generate(), examId: exam.id, questionId: selectedIds[i], order: i),
      ],
    );
    return Result.ok(exam);
  }
}
