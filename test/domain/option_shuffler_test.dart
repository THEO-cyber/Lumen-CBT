import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/option_shuffler.dart';

Question _question({required QuestionType type}) {
  final now = DateTime.utc(2026, 1, 1);
  return Question(
    id: 'q1',
    subjectId: 's1',
    type: type,
    stem: 'stem',
    marks: 1,
    difficulty: Difficulty.easy,
    options: [
      for (final id in ['a', 'b', 'c', 'd'])
        QuestionOption(
          id: id,
          questionId: 'q1',
          label: id.toUpperCase(),
          text: id,
          isCorrect: id == 'a',
          order: ['a', 'b', 'c', 'd'].indexOf(id),
        ),
    ],
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  const shuffler = OptionShuffler();
  final question = _question(type: QuestionType.singleChoice);

  test('the same (attemptId, questionId) always yields the same order', () {
    final first = shuffler.shuffle(attemptId: 'attempt-1', question: question, enabled: true);
    final second = shuffler.shuffle(attemptId: 'attempt-1', question: question, enabled: true);
    expect(first.map((o) => o.id).toList(), second.map((o) => o.id).toList());
  });

  test('different attempts are very likely to see a different order', () {
    final a = shuffler.shuffle(attemptId: 'attempt-A', question: question, enabled: true);
    final b = shuffler.shuffle(attemptId: 'attempt-B', question: question, enabled: true);
    expect(a.map((o) => o.id).toList(), isNot(equals(b.map((o) => o.id).toList())));
  });

  test('the shuffled list is a permutation, nothing lost or duplicated', () {
    final shuffled = shuffler.shuffle(attemptId: 'attempt-X', question: question, enabled: true);
    expect(shuffled.map((o) => o.id).toSet(), {'a', 'b', 'c', 'd'});
  });

  test('disabled shuffling returns the authored order unchanged', () {
    final result = shuffler.shuffle(attemptId: 'attempt-1', question: question, enabled: false);
    expect(result.map((o) => o.id).toList(), ['a', 'b', 'c', 'd']);
  });

  test('matching questions are never reordered, even when enabled', () {
    final matching = _question(type: QuestionType.matching);
    final result =
        shuffler.shuffle(attemptId: 'attempt-1', question: matching, enabled: true);
    expect(result.map((o) => o.id).toList(), ['a', 'b', 'c', 'd']);
  });
}
