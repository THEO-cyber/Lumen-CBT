import 'package:equatable/equatable.dart';

import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/enums.dart';

class Exam extends Equatable {
  const Exam({
    required this.id,
    required this.title,
    required this.subjectId,
    required this.classId,
    required this.durationMin,
    required this.windowOpen,
    required this.windowClose,
    this.instructions,
    required this.passMark,
    this.totalMarks,
    required this.numberOfQuestions,
    required this.shuffleQuestions,
    required this.shuffleOptions,
    required this.navigationMode,
    required this.releasePolicy,
    required this.status,
    this.negativeMarkPerWrong,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String title;
  final String subjectId;
  final String classId;
  final int durationMin;
  final DateTime windowOpen;
  final DateTime windowClose;
  final String? instructions;
  final double passMark;
  final double? totalMarks;
  final int numberOfQuestions;
  final bool shuffleQuestions;
  final bool shuffleOptions;
  final NavigationMode navigationMode;
  final ReleasePolicy releasePolicy;
  final ExamStatus status;

  /// FR-EX-08: e.g. 0.25 deducted per wrong single/true-false answer. Null
  /// or 0 disables negative marking.
  final double? negativeMarkPerWrong;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  bool get isPublished => status != ExamStatus.draft && status != ExamStatus.pendingApproval;

  /// Whether [at] falls inside the exam window (FR-TK-01 / section 7.1).
  ///
  /// Checked against the window timestamps directly rather than only the
  /// `open` status, so a student is never blocked by the status-sweep
  /// (`RefreshExamWindowStatusesUseCase`) lagging the clock by up to its
  /// poll interval — that sweep is for display purposes, not access
  /// control. `scheduled` counts as open-able; `closed`/`archived` never do.
  bool isOpenAt(DateTime at) =>
      (status == ExamStatus.open || status == ExamStatus.scheduled) &&
      !at.isBefore(windowOpen) &&
      at.isBefore(windowClose);

  Exam copyWith({
    ExamStatus? status,
    double? totalMarks,
    int? numberOfQuestions,
    DateTime? updatedAt,
  }) =>
      Exam(
        id: id,
        title: title,
        subjectId: subjectId,
        classId: classId,
        durationMin: durationMin,
        windowOpen: windowOpen,
        windowClose: windowClose,
        instructions: instructions,
        passMark: passMark,
        totalMarks: totalMarks ?? this.totalMarks,
        numberOfQuestions: numberOfQuestions ?? this.numberOfQuestions,
        shuffleQuestions: shuffleQuestions,
        shuffleOptions: shuffleOptions,
        navigationMode: navigationMode,
        releasePolicy: releasePolicy,
        status: status ?? this.status,
        negativeMarkPerWrong: negativeMarkPerWrong,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt,
      );

  @override
  List<Object?> get props => [
        id,
        title,
        subjectId,
        classId,
        durationMin,
        windowOpen,
        windowClose,
        instructions,
        passMark,
        totalMarks,
        numberOfQuestions,
        shuffleQuestions,
        shuffleOptions,
        navigationMode,
        releasePolicy,
        status,
        negativeMarkPerWrong,
        createdAt,
        updatedAt,
        deletedAt,
      ];
}

/// Links a bank [Question] into an [Exam]. Once the exam is published,
/// [snapshot] freezes the question content (FR-EX-11) so later bank edits
/// never change a past paper or a past correction.
class ExamQuestion extends Equatable {
  const ExamQuestion({
    required this.id,
    required this.examId,
    required this.questionId,
    required this.order,
    this.marksOverride,
    this.snapshot,
  });

  final String id;
  final String examId;
  final String questionId;
  final int order;
  final double? marksOverride;
  final Question? snapshot;

  double marksFor(Question liveQuestion) => marksOverride ?? liveQuestion.marks;

  /// Used to swap in a per-student option order on [snapshot] (see
  /// [OptionShuffler]) without touching anything persisted.
  ExamQuestion copyWith({Question? snapshot}) => ExamQuestion(
        id: id,
        examId: examId,
        questionId: questionId,
        order: order,
        marksOverride: marksOverride,
        snapshot: snapshot ?? this.snapshot,
      );

  @override
  List<Object?> get props =>
      [id, examId, questionId, order, marksOverride, snapshot];
}

class ExamAssignment extends Equatable {
  const ExamAssignment({
    required this.id,
    required this.examId,
    required this.studentId,
  });

  final String id;
  final String examId;
  final String studentId;

  @override
  List<Object?> get props => [id, examId, studentId];
}
