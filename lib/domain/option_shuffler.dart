import 'dart:math';

import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/enums.dart';

/// Derives a per-student option order without persisting it: the exam's
/// question content is already frozen once in `exam_questions.snapshot`
/// (shared by every student), so only the *display order* needs to vary
/// per student, and only for the lifetime of one attempt.
///
/// The order is a pure function of (attemptId, questionId), seeded with a
/// hand-rolled FNV-1a hash rather than [String.hashCode] (which Dart does
/// not guarantee is stable across releases): a resumed attempt
/// (FR-TK-07) must show the exact same order it showed before the crash.
class OptionShuffler {
  const OptionShuffler();

  List<QuestionOption> shuffle({
    required String attemptId,
    required Question question,
    required bool enabled,
  }) {
    // Matching questions encode meaning in their left/right grouping, not
    // in display order; shuffling could silently relabel pairs.
    if (!enabled || question.type == QuestionType.matching) {
      return question.options;
    }
    final seed = _fnv1a32('$attemptId:${question.id}');
    final shuffled = [...question.options];
    shuffled.shuffle(Random(seed));
    return shuffled;
  }

  int _fnv1a32(String input) {
    const fnvPrime = 0x01000193;
    var hash = 0x811c9dc5;
    for (final codeUnit in input.codeUnits) {
      hash = (hash ^ codeUnit) & 0xFFFFFFFF;
      hash = (hash * fnvPrime) & 0xFFFFFFFF;
    }
    return hash;
  }
}
