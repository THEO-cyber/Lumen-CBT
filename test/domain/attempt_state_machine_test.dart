import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/domain/attempt_state_machine.dart';
import 'package:lumen/domain/enums.dart';

void main() {
  const machine = AttemptStateMachine();

  group('valid transitions (SRS section 7.2 table)', () {
    test('inProgress -> submitted on studentConfirmsSubmit', () {
      expect(
        machine.next(AttemptStatus.inProgress, AttemptEvent.studentConfirmsSubmit),
        AttemptStatus.submitted,
      );
    });

    test('inProgress -> autoSubmitted on deadlineReached', () {
      expect(
        machine.next(AttemptStatus.inProgress, AttemptEvent.deadlineReached),
        AttemptStatus.autoSubmitted,
      );
    });

    test('inProgress -> adminSubmitted on adminForceSubmit', () {
      expect(
        machine.next(AttemptStatus.inProgress, AttemptEvent.adminForceSubmit),
        AttemptStatus.adminSubmitted,
      );
    });

    test('any submitted status -> graded on scoringFinished', () {
      for (final from in AttemptStateMachine.submittedStatuses) {
        expect(machine.next(from, AttemptEvent.scoringFinished), AttemptStatus.graded);
      }
    });

    test('graded -> partiallyGraded on essayMarkingPending', () {
      expect(
        machine.next(AttemptStatus.graded, AttemptEvent.essayMarkingPending),
        AttemptStatus.partiallyGraded,
      );
    });

    test('partiallyGraded -> graded once the essay is marked', () {
      expect(
        machine.next(AttemptStatus.partiallyGraded, AttemptEvent.scoringFinished),
        AttemptStatus.graded,
      );
    });

    test('graded -> released on releasePolicyMet', () {
      expect(
        machine.next(AttemptStatus.graded, AttemptEvent.releasePolicyMet),
        AttemptStatus.released,
      );
    });

    test('autoSubmitted/adminSubmitted -> inProgress on adminReopens', () {
      expect(
        machine.next(AttemptStatus.autoSubmitted, AttemptEvent.adminReopens),
        AttemptStatus.inProgress,
      );
      expect(
        machine.next(AttemptStatus.adminSubmitted, AttemptEvent.adminReopens),
        AttemptStatus.inProgress,
      );
    });
  });

  group('illegal transitions are rejected', () {
    test('a submitted attempt cannot be submitted again', () {
      expect(
        machine.canFire(AttemptStatus.submitted, AttemptEvent.studentConfirmsSubmit),
        isFalse,
      );
      expect(
        machine.canFire(AttemptStatus.submitted, AttemptEvent.deadlineReached),
        isFalse,
      );
    });

    test('a manually submitted attempt cannot be reopened (not in the table)', () {
      expect(
        machine.canFire(AttemptStatus.submitted, AttemptEvent.adminReopens),
        isFalse,
      );
    });

    test('released is terminal', () {
      for (final event in [
        AttemptEvent.studentConfirmsSubmit,
        AttemptEvent.deadlineReached,
        AttemptEvent.adminForceSubmit,
        AttemptEvent.scoringFinished,
        AttemptEvent.essayMarkingPending,
        AttemptEvent.releasePolicyMet,
        AttemptEvent.adminReopens,
      ]) {
        expect(machine.canFire(AttemptStatus.released, event), isFalse);
      }
    });

    test('inProgress cannot jump straight to graded', () {
      expect(
        machine.canFire(AttemptStatus.inProgress, AttemptEvent.scoringFinished),
        isFalse,
      );
    });
  });

  group('isFinished', () {
    test('is false only for inProgress', () {
      expect(AttemptStateMachine.isFinished(AttemptStatus.inProgress), isFalse);
      for (final status in AttemptStatus.values.where((s) => s != AttemptStatus.inProgress)) {
        expect(AttemptStateMachine.isFinished(status), isTrue);
      }
    });
  });
}
