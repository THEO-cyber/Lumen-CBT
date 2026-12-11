import 'package:csv/csv.dart';

import 'package:lumen/core/failures.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/application/students/generate_student_logins_use_case.dart';
import 'package:lumen/domain/repositories/academic_repository.dart';

/// Parses a class-list CSV into [StudentRowInput]s for
/// [GenerateStudentLoginsUseCase] (FR-AUTH-03's bulk path). Expects a
/// header row with `fullName` and `className` columns (case-insensitive);
/// `gender` and `matricule` are optional. Validates every row before
/// returning any of them, matching [GenerateStudentLoginsUseCase]'s own
/// all-or-nothing rule: a CSV with one bad row should create no students
/// at all.
class ParseStudentCsvUseCase {
  ParseStudentCsvUseCase({required AcademicRepository academicRepository}) : _academic = academicRepository;

  final AcademicRepository _academic;

  Future<Result<List<StudentRowInput>>> call({required String csvContent}) async {
    final normalized = csvContent.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final rows = const CsvToListConverter(eol: '\n', shouldParseNumbers: false).convert(normalized);
    if (rows.isEmpty) {
      return const Result.err(ValidationFailure('The CSV file is empty'));
    }

    final header = rows.first.map((cell) => cell.toString().trim().toLowerCase()).toList();
    final fullNameCol = header.indexOf('fullname');
    final classNameCol = header.indexOf('classname');
    final genderCol = header.indexOf('gender');
    final matriculeCol = header.indexOf('matricule');
    if (fullNameCol == -1 || classNameCol == -1) {
      return const Result.err(
        ValidationFailure('The CSV header must include fullName and className columns'),
      );
    }

    final classIdByName = {
      for (final c in await _academic.listClasses()) c.name.trim().toLowerCase(): c.id,
    };

    final parsed = <StudentRowInput>[];
    final fieldErrors = <String, String>{};
    for (var i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.every((cell) => cell.toString().trim().isEmpty)) continue;

      final fullName = _cell(row, fullNameCol);
      final className = _cell(row, classNameCol);
      final rowLabel = 'row ${i + 1}';

      if (fullName == null || fullName.isEmpty) {
        fieldErrors[rowLabel] = 'Missing full name';
        continue;
      }
      final classId = classIdByName[className?.toLowerCase()];
      if (classId == null) {
        fieldErrors[rowLabel] = 'Unknown class "${className ?? ''}"';
        continue;
      }
      parsed.add(StudentRowInput(
        fullName: fullName,
        classId: classId,
        gender: _cell(row, genderCol),
        matricule: _cell(row, matriculeCol),
      ));
    }

    if (fieldErrors.isNotEmpty) {
      return Result.err(ValidationFailure('Some rows could not be read', fieldErrors: fieldErrors));
    }
    return Result.ok(parsed);
  }

  String? _cell(List<dynamic> row, int index) {
    if (index == -1 || index >= row.length) return null;
    final text = row[index].toString().trim();
    return text.isEmpty ? null : text;
  }
}
