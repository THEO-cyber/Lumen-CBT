import 'package:equatable/equatable.dart';

import 'package:lumen/domain/enums.dart';

/// A student's result for one exam or uploaded assessment (section 6).
/// Named `ExamResult` to avoid clashing with [core.Result].
class ExamResult extends Equatable {
  const ExamResult({
    required this.id,
    required this.studentId,
    this.examId,
    this.attemptId,
    required this.score,
    required this.maxScore,
    required this.grade,
    required this.isPass,
    required this.source,
    this.releasedAt,
    this.remark,
    required this.timeUsedSec,
    required this.createdAt,
  });

  final String id;
  final String studentId;
  final String? examId;
  final String? attemptId;
  final double score;
  final double maxScore;
  final String grade;

  /// Whether [score] meets the exam's configured pass mark (FR-EX-05),
  /// independent of the grade-scale label in [grade].
  final bool isPass;
  final ResultSource source;
  final DateTime? releasedAt;
  final String? remark;
  final int timeUsedSec;
  final DateTime createdAt;

  double get percentage => maxScore <= 0 ? 0 : (score / maxScore) * 100;

  bool get isReleased => releasedAt != null;

  @override
  List<Object?> get props => [
        id,
        studentId,
        examId,
        attemptId,
        score,
        maxScore,
        grade,
        isPass,
        source,
        releasedAt,
        remark,
        timeUsedSec,
        createdAt,
      ];
}
