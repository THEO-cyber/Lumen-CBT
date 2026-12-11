import 'package:equatable/equatable.dart';

import 'package:lumen/domain/entities/student_account.dart';
import 'package:lumen/domain/repositories/result_repository.dart';
import 'package:lumen/domain/repositories/student_repository.dart';

/// One student's standing in their class's Hall of Fame: their average
/// percentage across every released result (CBT or uploaded alike - both
/// represent real assessed work), highest first.
class HallOfFameEntry extends Equatable {
  const HallOfFameEntry({
    required this.student,
    required this.averagePercentage,
    required this.completedCount,
  });

  final StudentAccount student;
  final double averagePercentage;
  final int completedCount;

  @override
  List<Object?> get props => [student, averagePercentage, completedCount];
}

/// Ranks a class by average released-result percentage (section:
/// gamification Hall of Fame). A student with fewer than [minCompleted]
/// released results is left out, so one early result does not vault
/// someone to the top before they have a real track record.
class LoadHallOfFameUseCase {
  LoadHallOfFameUseCase({
    required StudentRepository studentRepository,
    required ResultRepository resultRepository,
  })  : _students = studentRepository,
        _results = resultRepository;

  final StudentRepository _students;
  final ResultRepository _results;

  Future<List<HallOfFameEntry>> call({required String classId, int minCompleted = 1}) async {
    final students = await _students.listByClass(classId);
    final entries = <HallOfFameEntry>[];
    for (final student in students) {
      final results =
          (await _results.listForStudent(student.user.id)).where((r) => r.isReleased).toList();
      if (results.length < minCompleted) continue;
      final average = results.map((r) => r.percentage).reduce((a, b) => a + b) / results.length;
      entries.add(HallOfFameEntry(
        student: student,
        averagePercentage: average,
        completedCount: results.length,
      ));
    }
    entries.sort((a, b) => b.averagePercentage.compareTo(a.averagePercentage));
    return entries;
  }
}
