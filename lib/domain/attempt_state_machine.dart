import 'package:lumen/domain/enums.dart';

/// Encodes exactly the transition table in SRS section 7.2, so the timer
/// and auto-submit rules are provable and testable (section 3.3 "State
/// machine for attempts") instead of scattered `if` checks.
class AttemptEvent {
  const AttemptEvent._(this.name);

  final String name;

  static const studentConfirmsSubmit = AttemptEvent._('studentConfirmsSubmit');
  static const deadlineReached = AttemptEvent._('deadlineReached');
  static const adminForceSubmit = AttemptEvent._('adminForceSubmit');
  static const scoringFinished = AttemptEvent._('scoringFinished');
  static const essayMarkingPending = AttemptEvent._('essayMarkingPending');
  static const releasePolicyMet = AttemptEvent._('releasePolicyMet');
  static const adminReopens = AttemptEvent._('adminReopens');

  @override
  String toString() => name;
}

class AttemptStateMachine {
  const AttemptStateMachine();

  static const Map<AttemptStatus, Map<AttemptEvent, AttemptStatus>> _transitions = {
    AttemptStatus.inProgress: {
      AttemptEvent.studentConfirmsSubmit: AttemptStatus.submitted,
      AttemptEvent.deadlineReached: AttemptStatus.autoSubmitted,
      AttemptEvent.adminForceSubmit: AttemptStatus.adminSubmitted,
    },
    AttemptStatus.submitted: {
      AttemptEvent.scoringFinished: AttemptStatus.graded,
    },
    AttemptStatus.autoSubmitted: {
      AttemptEvent.scoringFinished: AttemptStatus.graded,
      AttemptEvent.adminReopens: AttemptStatus.inProgress,
    },
    AttemptStatus.adminSubmitted: {
      AttemptEvent.scoringFinished: AttemptStatus.graded,
      AttemptEvent.adminReopens: AttemptStatus.inProgress,
    },
    AttemptStatus.graded: {
      AttemptEvent.essayMarkingPending: AttemptStatus.partiallyGraded,
      AttemptEvent.releasePolicyMet: AttemptStatus.released,
    },
    AttemptStatus.partiallyGraded: {
      AttemptEvent.scoringFinished: AttemptStatus.graded,
    },
    AttemptStatus.released: {},
  };

  /// Every status an attempt may move to from [from] via [event].
  AttemptStatus? next(AttemptStatus from, AttemptEvent event) =>
      _transitions[from]?[event];

  bool canFire(AttemptStatus from, AttemptEvent event) =>
      next(from, event) != null;

  /// Statuses in which the attempt is finished writing but not yet scored.
  static const submittedStatuses = {
    AttemptStatus.submitted,
    AttemptStatus.autoSubmitted,
    AttemptStatus.adminSubmitted,
  };

  /// Statuses in which the student may no longer answer or re-enter the
  /// exam (FR-TK-08: the same login cannot start the exam again).
  static bool isFinished(AttemptStatus status) =>
      status != AttemptStatus.inProgress;
}
