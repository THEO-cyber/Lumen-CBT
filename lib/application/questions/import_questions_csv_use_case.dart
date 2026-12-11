import 'package:csv/csv.dart';

import 'package:lumen/application/questions/question_validator.dart';
import 'package:lumen/core/clock.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/core/id_generator.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/entities/answer_key.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/academic_repository.dart';
import 'package:lumen/domain/repositories/question_repository.dart';

/// FR-EX-01: bulk-authors a subject's question bank from a CSV file,
/// alongside the one-by-one [CreateQuestionUseCase] editor path. One flat
/// row describes one question of any type; columns a type does not need
/// are simply left blank.
///
/// Expected header (case-insensitive; `type`, `stem` and `marks` are the
/// only columns every row needs):
/// `type,stem,marks,difficulty,topic,explanation,optionA,optionA_correct,
/// optionB,optionB_correct,optionC,optionC_correct,optionD,optionD_correct,
/// optionE,optionE_correct,correctAnswer,fillInAnswers,numericValue,
/// numericTolerance,matchingPairs,rubric`
///
/// - `type`: singleChoice/multiSelect/trueFalse/fillIn/numeric/matching/
///   essay (a few friendly aliases are accepted too, e.g. "multi").
/// - singleChoice/multiSelect: fill in `optionA`.."optionE" text and mark
///   each correct one's `_correct` column `true`/`yes`/`1`.
/// - trueFalse: `correctAnswer` is `true` or `false`; the optionX columns
///   are ignored (True/False options are generated automatically).
/// - fillIn: `fillInAnswers` is a `;`-separated list of accepted answers.
/// - numeric: `numericValue` and `numericTolerance`.
/// - matching: `matchingPairs` is `;`-separated `Left=Right` pairs.
/// - essay: `rubric` is optional free text.
///
/// Validates and resolves every row (via the same [validateQuestion]
/// rules the one-by-one editor uses) before creating any of them - a bad
/// row anywhere in a big import leaves nothing half-created, matching the
/// all-or-nothing contract already used for CSV student import.
class ImportQuestionsCsvUseCase {
  ImportQuestionsCsvUseCase({
    required QuestionRepository questionRepository,
    required AcademicRepository academicRepository,
    required IdGenerator idGenerator,
    required Clock clock,
  })  : _questions = questionRepository,
        _academic = academicRepository,
        _ids = idGenerator,
        _clock = clock;

  final QuestionRepository _questions;
  final AcademicRepository _academic;
  final IdGenerator _ids;
  final Clock _clock;

  static const _optionLetters = ['A', 'B', 'C', 'D', 'E'];

  Future<Result<List<Question>>> call({
    required String subjectId,
    required String csvContent,
  }) async {
    final normalized = csvContent.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final rows = const CsvToListConverter(eol: '\n', shouldParseNumbers: false).convert(normalized);
    if (rows.isEmpty) {
      return const Result.err(ValidationFailure('The CSV file is empty'));
    }

    final header = rows.first.map((cell) => cell.toString().trim().toLowerCase()).toList();
    int indexOf(String name) => header.indexOf(name);

    final typeCol = indexOf('type');
    final stemCol = indexOf('stem');
    final marksCol = indexOf('marks');
    if (typeCol == -1 || stemCol == -1 || marksCol == -1) {
      return const Result.err(
        ValidationFailure('The CSV header must include type, stem and marks columns'),
      );
    }
    final difficultyCol = indexOf('difficulty');
    final topicCol = indexOf('topic');
    final explanationCol = indexOf('explanation');
    final correctAnswerCol = indexOf('correctanswer');
    final fillInAnswersCol = indexOf('fillinanswers');
    final numericValueCol = indexOf('numericvalue');
    final numericToleranceCol = indexOf('numerictolerance');
    final matchingPairsCol = indexOf('matchingpairs');
    final rubricCol = indexOf('rubric');
    final optionCols = {
      for (final letter in _optionLetters)
        letter: (
          text: indexOf('option${letter.toLowerCase()}'),
          correct: indexOf('option${letter.toLowerCase()}_correct'),
        ),
    };

    final topicsByName = {
      for (final t in await _academic.listTopics(subjectId)) t.name.trim().toLowerCase(): t.id,
    };

    final now = _clock.now();
    final questions = <Question>[];
    final fieldErrors = <String, String>{};

    for (var i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.every((cell) => cell.toString().trim().isEmpty)) continue;
      final rowLabel = 'row ${i + 1}';

      final type = _parseType(_cell(row, typeCol));
      if (type == null) {
        fieldErrors[rowLabel] = 'Unknown question type "${_cell(row, typeCol) ?? ''}"';
        continue;
      }
      final stem = _cell(row, stemCol);
      if (stem == null) {
        fieldErrors[rowLabel] = 'Missing stem';
        continue;
      }
      final marks = double.tryParse(_cell(row, marksCol) ?? '');
      if (marks == null) {
        fieldErrors[rowLabel] = 'marks must be a number';
        continue;
      }

      String? topicId;
      final topicName = _cell(row, topicCol);
      if (topicName != null) {
        topicId = topicsByName[topicName.toLowerCase()];
        if (topicId == null) {
          fieldErrors[rowLabel] = 'Unknown topic "$topicName"';
          continue;
        }
      }

      final questionId = _ids.generate();
      var options = const <QuestionOption>[];
      AnswerKey? answerKey;
      String? rowError;

      switch (type) {
        case QuestionType.singleChoice:
        case QuestionType.multiSelect:
          final built = _buildChoiceOptions(row, optionCols, questionId);
          if (built == null) {
            rowError = 'Provide at least two options (optionA, optionB, ...)';
          } else {
            options = built;
          }
        case QuestionType.trueFalse:
          final correct = _cell(row, correctAnswerCol)?.toLowerCase();
          if (correct != 'true' && correct != 'false') {
            rowError = 'correctAnswer must be "true" or "false"';
          } else {
            options = [
              QuestionOption(
                id: _ids.generate(),
                questionId: questionId,
                label: 'A',
                text: 'True',
                isCorrect: correct == 'true',
                order: 0,
              ),
              QuestionOption(
                id: _ids.generate(),
                questionId: questionId,
                label: 'B',
                text: 'False',
                isCorrect: correct == 'false',
                order: 1,
              ),
            ];
          }
        case QuestionType.fillIn:
          final answers = (_cell(row, fillInAnswersCol) ?? '')
              .split(';')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();
          if (answers.isEmpty) {
            rowError = 'Provide at least one accepted answer in fillInAnswers';
          } else {
            answerKey = FillInAnswerKey(answers);
          }
        case QuestionType.numeric:
          final value = double.tryParse(_cell(row, numericValueCol) ?? '');
          if (value == null) {
            rowError = 'numericValue must be a number';
          } else {
            final tolerance = double.tryParse(_cell(row, numericToleranceCol) ?? '') ?? 0;
            answerKey = NumericAnswerKey(value: value, tolerance: tolerance);
          }
        case QuestionType.matching:
          final built = _buildMatching(row, matchingPairsCol, questionId);
          if (built == null) {
            rowError = 'Provide at least one pair in matchingPairs, as Left=Right;Left2=Right2';
          } else {
            options = built.options;
            answerKey = built.key;
          }
        case QuestionType.essay:
          final rubric = _cell(row, rubricCol);
          answerKey = rubric == null ? null : EssayAnswerKey(rubric: rubric);
      }

      if (rowError != null) {
        fieldErrors[rowLabel] = rowError;
        continue;
      }

      final question = Question(
        id: questionId,
        subjectId: subjectId,
        type: type,
        stem: stem,
        marks: marks,
        difficulty: _parseDifficulty(_cell(row, difficultyCol)),
        topicId: topicId,
        explanation: _cell(row, explanationCol),
        answerKey: answerKey,
        options: options,
        createdAt: now,
        updatedAt: now,
      );

      final failure = validateQuestion(question);
      if (failure != null) {
        fieldErrors[rowLabel] = failure.fieldErrors.values.join('; ');
        continue;
      }
      questions.add(question);
    }

    if (fieldErrors.isNotEmpty) {
      return Result.err(
        ValidationFailure('${fieldErrors.length} row(s) failed validation', fieldErrors: fieldErrors),
      );
    }
    if (questions.isEmpty) {
      return const Result.err(ValidationFailure('The CSV file has no question rows'));
    }

    await _questions.createMany(questions);
    return Result.ok(questions);
  }

  List<QuestionOption>? _buildChoiceOptions(
    List<dynamic> row,
    Map<String, ({int text, int correct})> cols,
    String questionId,
  ) {
    final options = <QuestionOption>[];
    var order = 0;
    for (final letter in _optionLetters) {
      final letterCols = cols[letter]!;
      final text = _cell(row, letterCols.text);
      if (text == null) continue;
      final correctRaw = _cell(row, letterCols.correct)?.toLowerCase();
      final isCorrect = correctRaw == 'true' || correctRaw == 'yes' || correctRaw == '1';
      options.add(QuestionOption(
        id: _ids.generate(),
        questionId: questionId,
        label: letter,
        text: text,
        isCorrect: isCorrect,
        order: order++,
      ));
    }
    return options.length >= 2 ? options : null;
  }

  ({List<QuestionOption> options, MatchingAnswerKey key})? _buildMatching(
    List<dynamic> row,
    int col,
    String questionId,
  ) {
    final raw = _cell(row, col);
    if (raw == null) return null;
    final pairs = raw.split(';').map((p) => p.trim()).where((p) => p.isNotEmpty).toList();
    if (pairs.isEmpty) return null;

    final options = <QuestionOption>[];
    final correctPairs = <String, String>{};
    for (var i = 0; i < pairs.length; i++) {
      final parts = pairs[i].split('=');
      if (parts.length != 2 || parts[0].trim().isEmpty || parts[1].trim().isEmpty) return null;
      final leftId = _ids.generate();
      final rightId = _ids.generate();
      options.add(QuestionOption(
        id: leftId,
        questionId: questionId,
        label: 'L${i + 1}',
        text: parts[0].trim(),
        isCorrect: false,
        order: i,
        matchGroup: 'left',
      ));
      options.add(QuestionOption(
        id: rightId,
        questionId: questionId,
        label: 'R${i + 1}',
        text: parts[1].trim(),
        isCorrect: false,
        order: i,
        matchGroup: 'right',
      ));
      correctPairs[leftId] = rightId;
    }
    return (options: options, key: MatchingAnswerKey(correctPairs));
  }

  QuestionType? _parseType(String? raw) {
    if (raw == null) return null;
    final key = raw.trim().toLowerCase().replaceAll(RegExp(r'[\s/_-]'), '');
    return switch (key) {
      'singlechoice' || 'single' => QuestionType.singleChoice,
      'multiselect' || 'multi' || 'multiplechoice' => QuestionType.multiSelect,
      'truefalse' || 'tf' => QuestionType.trueFalse,
      'fillin' || 'fillintheblank' => QuestionType.fillIn,
      'numeric' || 'number' => QuestionType.numeric,
      'matching' || 'match' => QuestionType.matching,
      'essay' => QuestionType.essay,
      _ => null,
    };
  }

  Difficulty _parseDifficulty(String? raw) => switch (raw?.trim().toLowerCase()) {
        'easy' => Difficulty.easy,
        'hard' => Difficulty.hard,
        _ => Difficulty.medium,
      };

  String? _cell(List<dynamic> row, int index) {
    if (index == -1 || index >= row.length) return null;
    final text = row[index].toString().trim();
    return text.isEmpty ? null : text;
  }
}
