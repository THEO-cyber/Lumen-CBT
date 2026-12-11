import 'package:lumen/core/clock.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/core/id_generator.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/attempt_state_machine.dart';
import 'package:lumen/domain/entities/attempt.dart';
import 'package:lumen/domain/entities/exam_result.dart';
import 'package:lumen/domain/entities/grade_scale_registry.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/attempt_repository.dart';
import 'package:lumen/domain/repositories/exam_repository.dart';
import 'package:lumen/domain/repositories/result_repository.dart';
import 'package:lumen/domain/repositories/school_repository.dart';
import 'package:lumen/domain/scoring/scoring_engine.dart';

/// Section 7.4: the single place that scores an attempt and drives its
/// `submitted(-family) -> graded -> (partiallyGraded | released)`
/// transition. Shared by every submit path (manual/auto/admin) and by a
/// teacher's essay marking, which re-invokes this once all essays in the
/// attempt have a mark, so there is exactly one scoring code path.
class GradeAttemptUseCase {
  GradeAttemptUseCase({
    required AttemptRepository attemptRepository,
    required ExamRepository examRepository,
    required ResultRepository resultRepository,
    required SchoolRepository schoolRepository,
    required IdGenerator idGenerator,
    required Clock clock,
    ScoringEngine? scoringEngine,
    GradeScaleRegistry? gradeScaleRegistry,
  })  : _attempts = attemptRepository,
        _exams = examRepository,
        _results = resultRepository,
        _schools = schoolRepository,
        _ids = idGenerator,
        _clock = clock,
        _scoring = scoringEngine ?? const ScoringEngine(),
        _gradeScales = gradeScaleRegistry ?? const GradeScaleRegistry();

  final AttemptRepository _attempts;
  final ExamRepository _exams;
  final ResultRepository _results;
  final SchoolRepository _schools;
  final IdGenerator _ids;
  final Clock _clock;
  final ScoringEngine _scoring;
  final GradeScaleRegistry _gradeScales;

  static const _machine = AttemptStateMachine();

  Future<Result<ExamResult>> call({required String attemptId}) async {
    final attempt = await _attempts.findById(attemptId);
    if (attempt == null) {
      return const Result.err(NotFoundFailure('Attempt not found'));
    }
    if (!_machine.canFire(attempt.status, AttemptEvent.scoringFinished)) {
      return Result.err(InvalidStateFailure(
        'Cannot grade an attempt that is ${attempt.status.name}',
      ));
    }

    final exam = await _exams.findById(attempt.examId);
    if (exam == null) {
      return const Result.err(UnexpectedFailure('Exam no longer exists'));
    }
    final examQuestions = await _exams.listExamQuestions(attempt.examId);
    final answers = await _attempts.listAnswers(attemptId);
    final answersByQuestionId = {for (final a in answers) a.questionId: a};

    var marksAwarded = 0.0;
    var marksAvailable = 0.0;
    var hasUnmarkedEssays = false;

    for (final eq in examQuestions) {
      final question = eq.snapshot;
      if (question == null) {
        return const Result.err(
          UnexpectedFailure('A published exam question is missing its frozen snapshot'),
        );
      }
      final available = eq.marksFor(question);
      marksAvailable += available;
      final answer = answersByQuestionId[eq.questionId];

      if (question.type == QuestionType.essay && answer?.marksAwarded != null) {
        // A teacher already scored this essay (see MarkEssayAnswerUseCase);
        // keep that mark rather than re-running the always-zero scorer.
        marksAwarded += answer!.marksAwarded!;
        continue;
      }

      final scored = _scoring.scoreOne(
        question: question,
        marksAvailable: available,
        response: answer?.response,
        negativeMarkPerWrong: exam.negativeMarkPerWrong,
      );
      marksAwarded += scored.marksAwarded;
      hasUnmarkedEssays = hasUnmarkedEssays || scored.needsManualMarking;

      if (answer != null) {
        await _attempts.upsertAnswer(Answer(
          id: answer.id,
          attemptId: answer.attemptId,
          questionId: answer.questionId,
          questionType: answer.questionType,
          response: answer.response,
          isFlagged: answer.isFlagged,
          savedAt: answer.savedAt,
          // Null (not 0) while a manual mark is still owed, so a later
          // re-grade can tell "unmarked" apart from "teacher gave zero".
          marksAwarded: scored.needsManualMarking ? null : scored.marksAwarded,
        ));
      }
    }

    var status = _machine.next(attempt.status, AttemptEvent.scoringFinished)!;
    if (hasUnmarkedEssays) {
      status = _machine.next(status, AttemptEvent.essayMarkingPending)!;
    } else if (_shouldAutoRelease(exam.releasePolicy) &&
        _machine.canFire(status, AttemptEvent.releasePolicyMet)) {
      status = _machine.next(status, AttemptEvent.releasePolicyMet)!;
    }
    await _attempts.save(attempt.copyWith(status: status));

    final now = _clock.now();
    final school = await _schools.getSchool();
    final gradeScale = _gradeScales.resolve(school?.gradeScaleId ?? 'gce-a-u');
    final percentage =
        marksAvailable <= 0 ? 0.0 : (marksAwarded / marksAvailable).clamp(0.0, 1.0) * 100;

    final existing = await _results.findByAttemptId(attemptId);
    final result = ExamResult(
      id: existing?.id ?? _ids.generate(),
      studentId: attempt.studentId,
      examId: attempt.examId,
      attemptId: attempt.id,
      score: marksAwarded,
      maxScore: marksAvailable,
      grade: gradeScale.bandFor(percentage).label,
      isPass: marksAwarded >= exam.passMark,
      source: ResultSource.cbt,
      releasedAt: status == AttemptStatus.released ? now : existing?.releasedAt,
      remark: existing?.remark,
      timeUsedSec: (attempt.submittedAt ?? now).difference(attempt.startedAt).inSeconds,
      createdAt: existing?.createdAt ?? now,
    );
    if (existing == null) {
      await _results.create(result);
    } else {
      await _results.update(result);
    }
    return Result.ok(result);
  }

  bool _shouldAutoRelease(ReleasePolicy policy) =>
      policy == ReleasePolicy.immediateWithCorrections || policy == ReleasePolicy.scoreOnly;
}
