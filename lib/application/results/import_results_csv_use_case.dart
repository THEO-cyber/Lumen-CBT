import 'package:csv/csv.dart';

import 'package:lumen/core/clock.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/core/id_generator.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/entities/exam_result.dart';
import 'package:lumen/domain/entities/grade_scale_registry.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/result_repository.dart';
import 'package:lumen/domain/repositories/school_repository.dart';
import 'package:lumen/domain/repositories/student_repository.dart';

/// FR-RS-09: lets a teacher record results for an assessment that was not
/// taken through Lumen's CBT engine (a paper exam, a practical, ...), in
/// bulk from a CSV, so every assessment a student sat ends up in the same
/// result history as their CBT attempts. [assessmentTitle] has nowhere of
/// its own to live in [ExamResult] (there is no CBT [Exam] behind an
/// upload), so it is recorded in [ExamResult.remark].
///
/// Expected header (case-insensitive): `examNumber,score,remark` - only
/// `examNumber` and `score` are required; a per-row `remark` is appended
/// to [assessmentTitle] rather than replacing it.
///
/// Validates and resolves every row before creating any result, matching
/// the all-or-nothing contract already used for CSV student/question
/// import.
class ImportResultsCsvUseCase {
  ImportResultsCsvUseCase({
    required StudentRepository studentRepository,
    required ResultRepository resultRepository,
    required SchoolRepository schoolRepository,
    required IdGenerator idGenerator,
    required Clock clock,
    GradeScaleRegistry? gradeScaleRegistry,
  })  : _students = studentRepository,
        _results = resultRepository,
        _schools = schoolRepository,
        _ids = idGenerator,
        _clock = clock,
        _gradeScales = gradeScaleRegistry ?? const GradeScaleRegistry();

  final StudentRepository _students;
  final ResultRepository _results;
  final SchoolRepository _schools;
  final IdGenerator _ids;
  final Clock _clock;
  final GradeScaleRegistry _gradeScales;

  Future<Result<List<ExamResult>>> call({
    required String assessmentTitle,
    required double maxScore,
    required String csvContent,
    double? passMark,
  }) async {
    if (assessmentTitle.trim().isEmpty) {
      return const Result.err(ValidationFailure('An assessment title is required'));
    }
    if (maxScore <= 0) {
      return const Result.err(ValidationFailure('Max score must be positive'));
    }

    final normalized = csvContent.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final rows = const CsvToListConverter(eol: '\n', shouldParseNumbers: false).convert(normalized);
    if (rows.isEmpty) {
      return const Result.err(ValidationFailure('The CSV file is empty'));
    }

    final header = rows.first.map((cell) => cell.toString().trim().toLowerCase()).toList();
    final examNumberCol = header.indexOf('examnumber');
    final scoreCol = header.indexOf('score');
    final remarkCol = header.indexOf('remark');
    if (examNumberCol == -1 || scoreCol == -1) {
      return const Result.err(
        ValidationFailure('The CSV header must include examNumber and score columns'),
      );
    }

    final school = await _schools.getSchool();
    final gradeScale = _gradeScales.resolve(school?.gradeScaleId ?? 'gce-a-u');
    final effectivePassMark = passMark ?? (maxScore * 0.5);
    final now = _clock.now();

    final results = <ExamResult>[];
    final fieldErrors = <String, String>{};

    for (var i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.every((cell) => cell.toString().trim().isEmpty)) continue;
      final rowLabel = 'row ${i + 1}';

      final examNumber = _cell(row, examNumberCol);
      if (examNumber == null) {
        fieldErrors[rowLabel] = 'Missing exam number';
        continue;
      }
      final student = await _students.findByExamNumber(examNumber);
      if (student == null) {
        fieldErrors[rowLabel] = 'Unknown exam number "$examNumber"';
        continue;
      }
      final score = double.tryParse(_cell(row, scoreCol) ?? '');
      if (score == null || score < 0 || score > maxScore) {
        fieldErrors[rowLabel] = 'score must be a number between 0 and $maxScore';
        continue;
      }

      final rowRemark = _cell(row, remarkCol);
      final percentage = (score / maxScore) * 100;
      results.add(ExamResult(
        id: _ids.generate(),
        studentId: student.user.id,
        score: score,
        maxScore: maxScore,
        grade: gradeScale.bandFor(percentage).label,
        isPass: score >= effectivePassMark,
        source: ResultSource.upload,
        releasedAt: now,
        remark: rowRemark == null ? assessmentTitle : '$assessmentTitle - $rowRemark',
        timeUsedSec: 0,
        createdAt: now,
      ));
    }

    if (fieldErrors.isNotEmpty) {
      return Result.err(
        ValidationFailure('${fieldErrors.length} row(s) failed validation', fieldErrors: fieldErrors),
      );
    }
    if (results.isEmpty) {
      return const Result.err(ValidationFailure('The CSV file has no result rows'));
    }

    for (final result in results) {
      await _results.create(result);
    }
    return Result.ok(results);
  }

  String? _cell(List<dynamic> row, int index) {
    if (index == -1 || index >= row.length) return null;
    final text = row[index].toString().trim();
    return text.isEmpty ? null : text;
  }
}
