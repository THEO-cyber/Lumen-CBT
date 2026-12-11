import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/application/questions/import_questions_csv_use_case.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/answer_key.dart';
import 'package:lumen/domain/entities/school.dart';
import 'package:lumen/domain/enums.dart';

import '../support/fake_clock.dart';
import '../support/test_container.dart';

void main() {
  late TestContainer c;
  late FakeClock clock;

  setUp(() async {
    c = TestContainer();
    clock = FakeClock(DateTime.utc(2026, 1, 1));
    await c.schoolRepository.createSession(AcademicSession(
      id: 'session-1',
      name: '2025/2026',
      isActive: true,
      createdAt: clock.now(),
    ));
    await c.academicRepository.createSubject(Subject(
      id: 'subject-1',
      name: 'Mathematics',
      code: 'MATH',
      createdAt: clock.now(),
    ));
    await c.academicRepository.createTopic(Topic(id: 'topic-1', subjectId: 'subject-1', name: 'Algebra'));
  });
  tearDown(() => c.close());

  ImportQuestionsCsvUseCase useCase() => ImportQuestionsCsvUseCase(
        questionRepository: c.questionRepository,
        academicRepository: c.academicRepository,
        idGenerator: c.idGenerator,
        clock: clock,
      );

  group('ImportQuestionsCsvUseCase', () {
    test('imports one question of every type from a single CSV', () async {
      const columns = [
        'type', 'stem', 'marks', 'difficulty', 'topic', 'explanation',
        'optionA', 'optionA_correct', 'optionB', 'optionB_correct', 'optionC', 'optionC_correct',
        'correctAnswer', 'fillInAnswers', 'numericValue', 'numericTolerance', 'matchingPairs', 'rubric',
      ];
      String rowOf(Map<String, String> values) =>
          columns.map((c) => values[c] ?? '').join(',');

      final csv = [
        columns.join(','),
        rowOf({
          'type': 'singleChoice', 'stem': 'What is 2+2?', 'marks': '2', 'difficulty': 'easy',
          'topic': 'Algebra', 'explanation': 'Basic addition',
          'optionA': '3', 'optionA_correct': 'false', 'optionB': '4', 'optionB_correct': 'true',
          'optionC': '5', 'optionC_correct': 'false',
        }),
        rowOf({
          'type': 'multiSelect', 'stem': 'Which are primes?', 'marks': '3', 'difficulty': 'medium',
          'optionA': '2', 'optionA_correct': 'true', 'optionB': '3', 'optionB_correct': 'true',
          'optionC': '4', 'optionC_correct': 'false',
        }),
        rowOf({
          'type': 'trueFalse', 'stem': 'The sky is blue', 'marks': '1', 'difficulty': 'easy',
          'correctAnswer': 'true',
        }),
        rowOf({
          'type': 'fillIn', 'stem': 'Capital of France is ___', 'marks': '2', 'difficulty': 'medium',
          'fillInAnswers': 'Paris;paris',
        }),
        rowOf({
          'type': 'numeric', 'stem': 'What is pi to 2dp?', 'marks': '2', 'difficulty': 'hard',
          'numericValue': '3.14', 'numericTolerance': '0.01',
        }),
        rowOf({
          'type': 'matching', 'stem': 'Match country to capital', 'marks': '4', 'difficulty': 'medium',
          'matchingPairs': 'France=Paris;Italy=Rome',
        }),
        rowOf({
          'type': 'essay', 'stem': 'Explain photosynthesis', 'marks': '5', 'difficulty': 'hard',
          'rubric': 'Mention sunlight and chlorophyll',
        }),
      ].join('\n');
      final result = await useCase().call(subjectId: 'subject-1', csvContent: csv);

      expect(result.isOk, isTrue, reason: result.failureOrNull?.message);
      final questions = result.valueOrNull!;
      expect(questions.length, 7);
      expect(questions[0].type, QuestionType.singleChoice);
      expect(questions[0].topicId, 'topic-1');
      expect(questions[0].correctOptions.single.text, '4');
      expect(questions[1].type, QuestionType.multiSelect);
      expect(questions[1].correctOptions.length, 2);
      expect(questions[2].type, QuestionType.trueFalse);
      expect(questions[2].correctOptions.single.text, 'True');
      expect(questions[3].type, QuestionType.fillIn);
      expect((questions[3].answerKey as FillInAnswerKey).acceptedAnswers, ['Paris', 'paris']);
      expect(questions[4].type, QuestionType.numeric);
      expect((questions[4].answerKey as NumericAnswerKey).value, 3.14);
      expect(questions[5].type, QuestionType.matching);
      expect((questions[5].answerKey as MatchingAnswerKey).correctPairs.length, 2);
      expect(questions[6].type, QuestionType.essay);
      expect((questions[6].answerKey as EssayAnswerKey).rubric, 'Mention sunlight and chlorophyll');

      final stored = await c.questionRepository.listBySubject('subject-1');
      expect(stored.length, 7);
    });

    test('rejects the whole batch when one row has an unknown type, creating nothing', () async {
      const csv = '''
type,stem,marks,optionA,optionA_correct,optionB,optionB_correct
singleChoice,Valid question,2,A,true,B,false
bogus,Bad row,2,,,,
''';
      final result = await useCase().call(subjectId: 'subject-1', csvContent: csv);

      expect(result.isErr, isTrue);
      final stored = await c.questionRepository.listBySubject('subject-1');
      expect(stored, isEmpty);
    });

    test('rejects a row with an unknown topic', () async {
      const csv = '''
type,stem,marks,topic,optionA,optionA_correct,optionB,optionB_correct
singleChoice,Valid question,2,Geometry,A,true,B,false
''';
      final result = await useCase().call(subjectId: 'subject-1', csvContent: csv);
      expect(result.isErr, isTrue);
    });

    test('rejects a single-choice row with fewer than two options', () async {
      const csv = '''
type,stem,marks,optionA,optionA_correct
singleChoice,Valid question,2,Only one option,true
''';
      final result = await useCase().call(subjectId: 'subject-1', csvContent: csv);
      expect(result.isErr, isTrue);
    });

    test('rejects a CSV missing required header columns', () async {
      const csv = '''
stem,marks
Missing a type column,2
''';
      final result = await useCase().call(subjectId: 'subject-1', csvContent: csv);
      expect(result.isErr, isTrue);
    });

    test('rejects an empty CSV', () async {
      final result = await useCase().call(subjectId: 'subject-1', csvContent: '');
      expect(result.isErr, isTrue);
    });
  });
}
