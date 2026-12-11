import 'package:equatable/equatable.dart';

import 'package:lumen/domain/entities/question_response.dart';
import 'package:lumen/domain/enums.dart';

/// One student's sitting of one exam (section 6, section 7).
///
/// [deadlineAt] is the single source of truth for the countdown: it is
/// computed once at creation as `min(startedAt + duration + extraTime,
/// exam.windowClose)` and never recomputed from the client, per the
/// "tamper-proof, crash-proof" rule in section 7.
class Attempt extends Equatable {
  const Attempt({
    required this.id,
    required this.examId,
    required this.studentId,
    required this.status,
    required this.startedAt,
    required this.deadlineAt,
    this.submittedAt,
    this.submitType,
    required this.extraTimeSec,
    required this.questionOrder,
    required this.focusLossCount,
    required this.isPreview,
    required this.reopenCount,
  });

  final String id;
  final String examId;
  final String studentId;
  final AttemptStatus status;
  final DateTime startedAt;
  final DateTime deadlineAt;
  final DateTime? submittedAt;
  final SubmitType? submitType;
  final int extraTimeSec;

  /// Ordered list of `exam_questions.id`, fixed at creation so a resumed
  /// attempt (FR-TK-07) sees the same order.
  final List<String> questionOrder;
  final int focusLossCount;

  /// FR-EX-10: SuperAdmin/teacher preview attempts never count.
  final bool isPreview;

  /// FR-SA-06 allows reopening an auto/admin-submitted attempt once.
  final int reopenCount;

  bool get isActive => status == AttemptStatus.inProgress;

  Duration remainingAt(DateTime now) {
    final remaining = deadlineAt.difference(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }

  bool isExpiredAt(DateTime now) => !now.isBefore(deadlineAt);

  Attempt copyWith({
    AttemptStatus? status,
    DateTime? deadlineAt,
    DateTime? submittedAt,
    SubmitType? submitType,
    int? extraTimeSec,
    int? focusLossCount,
    int? reopenCount,
  }) =>
      Attempt(
        id: id,
        examId: examId,
        studentId: studentId,
        status: status ?? this.status,
        startedAt: startedAt,
        deadlineAt: deadlineAt ?? this.deadlineAt,
        submittedAt: submittedAt ?? this.submittedAt,
        submitType: submitType ?? this.submitType,
        extraTimeSec: extraTimeSec ?? this.extraTimeSec,
        questionOrder: questionOrder,
        focusLossCount: focusLossCount ?? this.focusLossCount,
        isPreview: isPreview,
        reopenCount: reopenCount ?? this.reopenCount,
      );

  @override
  List<Object?> get props => [
        id,
        examId,
        studentId,
        status,
        startedAt,
        deadlineAt,
        submittedAt,
        submitType,
        extraTimeSec,
        questionOrder,
        focusLossCount,
        isPreview,
        reopenCount,
      ];
}

/// One saved response within an attempt. Autosaved the instant the student
/// picks an answer (FR-TK-04); upserted, never duplicated, per
/// `unique(attempt_id, question_id)`.
class Answer extends Equatable {
  const Answer({
    required this.id,
    required this.attemptId,
    required this.questionId,
    required this.questionType,
    required this.response,
    required this.isFlagged,
    required this.savedAt,
    this.marksAwarded,
  });

  final String id;
  final String attemptId;
  final String questionId;

  /// Carried alongside [response] so a stored answer can always be
  /// decoded back to the right [QuestionResponse] subtype (fillIn and
  /// essay otherwise serialize to the same JSON shape).
  final QuestionType questionType;
  final QuestionResponse response;
  final bool isFlagged;
  final DateTime savedAt;

  /// Null until the attempt is graded; stays null for an essay awaiting
  /// teacher marking (FR-RS-07).
  final double? marksAwarded;

  Answer copyWith({
    QuestionResponse? response,
    bool? isFlagged,
    DateTime? savedAt,
    double? marksAwarded,
  }) =>
      Answer(
        id: id,
        attemptId: attemptId,
        questionId: questionId,
        questionType: questionType,
        response: response ?? this.response,
        isFlagged: isFlagged ?? this.isFlagged,
        savedAt: savedAt ?? this.savedAt,
        marksAwarded: marksAwarded ?? this.marksAwarded,
      );

  @override
  List<Object?> get props => [
        id,
        attemptId,
        questionId,
        questionType,
        response,
        isFlagged,
        savedAt,
        marksAwarded,
      ];
}
