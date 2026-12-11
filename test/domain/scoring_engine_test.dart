import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/domain/entities/answer_key.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/entities/question_response.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/scoring/scoring_engine.dart';

Question _choiceQuestion({
  required QuestionType type,
  required List<String> correctIds,
}) {
  final now = DateTime.utc(2026, 1, 1);
  return Question(
    id: 'q1',
    subjectId: 'subj1',
    type: type,
    stem: 'stem',
    marks: 10,
    difficulty: Difficulty.easy,
    options: [
      for (final id in ['a', 'b', 'c', 'd'])
        QuestionOption(
          id: id,
          questionId: 'q1',
          label: id.toUpperCase(),
          text: 'option $id',
          isCorrect: correctIds.contains(id),
          order: ['a', 'b', 'c', 'd'].indexOf(id),
        ),
    ],
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  const engine = ScoringEngine();
  final now = DateTime.utc(2026, 1, 1);

  group('singleChoice / trueFalse scoring', () {
    final question =
        _choiceQuestion(type: QuestionType.singleChoice, correctIds: ['b']);

    test('full marks for the correct option', () {
      final result = engine.scoreOne(
        question: question,
        marksAvailable: 10,
        response: const ChoiceResponse({'b'}),
      );
      expect(result.marksAwarded, 10);
      expect(result.needsManualMarking, isFalse);
    });

    test('zero marks for a wrong option, no negative marking configured', () {
      final result = engine.scoreOne(
        question: question,
        marksAvailable: 10,
        response: const ChoiceResponse({'a'}),
      );
      expect(result.marksAwarded, 0);
    });

    test('negative marking deducts the configured penalty for a wrong pick', () {
      final result = engine.scoreOne(
        question: question,
        marksAvailable: 10,
        response: const ChoiceResponse({'a'}),
        negativeMarkPerWrong: 0.25,
      );
      expect(result.marksAwarded, -0.25);
    });

    test('an unanswered question never incurs a negative-marking penalty', () {
      final result = engine.scoreOne(
        question: question,
        marksAvailable: 10,
        response: const ChoiceResponse({}),
        negativeMarkPerWrong: 0.25,
      );
      expect(result.marksAwarded, 0);
    });
  });

  group('multiSelect scoring (partial credit)', () {
    final question = _choiceQuestion(
      type: QuestionType.multiSelect,
      correctIds: ['a', 'b', 'c'],
    );

    test('all three correct picks earns full marks', () {
      final result = engine.scoreOne(
        question: question,
        marksAvailable: 9,
        response: const ChoiceResponse({'a', 'b', 'c'}),
      );
      expect(result.marksAwarded, 9);
    });

    test('2 correct picks out of 3, no wrong picks: 2/3 of the marks', () {
      final result = engine.scoreOne(
        question: question,
        marksAvailable: 9,
        response: const ChoiceResponse({'a', 'b'}),
      );
      expect(result.marksAwarded, closeTo(6, 0.0001));
    });

    test('2 correct + 1 wrong pick nets (2-1)/3 of the marks', () {
      final result = engine.scoreOne(
        question: question,
        marksAvailable: 9,
        response: const ChoiceResponse({'a', 'b', 'd'}),
      );
      expect(result.marksAwarded, closeTo(3, 0.0001));
    });

    test('more wrong picks than correct ones floors at zero, never negative', () {
      final result = engine.scoreOne(
        question: question,
        marksAvailable: 9,
        response: const ChoiceResponse({'d'}),
      );
      expect(result.marksAwarded, 0);
    });
  });

  group('fillIn scoring', () {
    final question = Question(
      id: 'q2',
      subjectId: 's1',
      type: QuestionType.fillIn,
      stem: 'Capital of Cameroon?',
      marks: 5,
      difficulty: Difficulty.easy,
      answerKey: const FillInAnswerKey(['Yaounde', 'Yaoundé']),
      options: const [],
      createdAt: now,
      updatedAt: now,
    );

    test('is case-insensitive and trims whitespace', () {
      final result = engine.scoreOne(
        question: question,
        marksAvailable: 5,
        response: const FillInResponse('  yaounde  '),
      );
      expect(result.marksAwarded, 5);
    });

    test('rejects an answer not in the accepted list', () {
      final result = engine.scoreOne(
        question: question,
        marksAvailable: 5,
        response: const FillInResponse('Douala'),
      );
      expect(result.marksAwarded, 0);
    });
  });

  group('numeric scoring', () {
    final question = Question(
      id: 'q3',
      subjectId: 's1',
      type: QuestionType.numeric,
      stem: 'Value of pi to 2dp?',
      marks: 4,
      difficulty: Difficulty.medium,
      answerKey: const NumericAnswerKey(value: 3.14, tolerance: 0.01),
      options: const [],
      createdAt: now,
      updatedAt: now,
    );

    test('within tolerance is correct', () {
      final result = engine.scoreOne(
        question: question,
        marksAvailable: 4,
        response: const NumericResponse(3.145),
      );
      expect(result.marksAwarded, 4);
    });

    test('outside tolerance is wrong', () {
      final result = engine.scoreOne(
        question: question,
        marksAvailable: 4,
        response: const NumericResponse(3.2),
      );
      expect(result.marksAwarded, 0);
    });

    test('a blank response is wrong, not a crash', () {
      final result = engine.scoreOne(
        question: question,
        marksAvailable: 4,
        response: const NumericResponse(null),
      );
      expect(result.marksAwarded, 0);
    });
  });

  group('matching scoring', () {
    final question = Question(
      id: 'q4',
      subjectId: 's1',
      type: QuestionType.matching,
      stem: 'Match the capitals',
      marks: 6,
      difficulty: Difficulty.medium,
      answerKey: const MatchingAnswerKey({'l1': 'r1', 'l2': 'r2', 'l3': 'r3'}),
      options: const [],
      createdAt: now,
      updatedAt: now,
    );

    test('marks split equally; 2 of 3 correct pairs earns 2/3', () {
      final result = engine.scoreOne(
        question: question,
        marksAvailable: 6,
        response: const MatchingResponse({'l1': 'r1', 'l2': 'r2', 'l3': 'rX'}),
      );
      expect(result.marksAwarded, closeTo(4, 0.0001));
    });
  });

  group('essay scoring', () {
    final question = Question(
      id: 'q5',
      subjectId: 's1',
      type: QuestionType.essay,
      stem: 'Discuss.',
      marks: 20,
      difficulty: Difficulty.hard,
      options: const [],
      createdAt: now,
      updatedAt: now,
    );

    test('flags for manual marking and awards zero when the student wrote something', () {
      final result = engine.scoreOne(
        question: question,
        marksAvailable: 20,
        response: const EssayResponse('My answer...'),
      );
      expect(result.marksAwarded, 0);
      expect(result.needsManualMarking, isTrue);
    });

    test('a blank essay needs no manual marking', () {
      final result = engine.scoreOne(
        question: question,
        marksAvailable: 20,
        response: const EssayResponse(''),
      );
      expect(result.marksAwarded, 0);
      expect(result.needsManualMarking, isFalse);
    });
  });

  group('AttemptScore.percentage', () {
    test('matches the section 7.4 formula', () {
      const score = AttemptScore(
        marksAwarded: 15,
        marksAvailable: 20,
        hasUnmarkedEssays: false,
      );
      expect(score.percentage, 75);
    });

    test('is clamped to [0, 100] even with negative marking', () {
      const negative = AttemptScore(
        marksAwarded: -3,
        marksAvailable: 20,
        hasUnmarkedEssays: false,
      );
      expect(negative.percentage, 0);
    });
  });
}
