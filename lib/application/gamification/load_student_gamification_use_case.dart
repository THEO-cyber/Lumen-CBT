import 'package:lumen/domain/gamification/gamification_calculator.dart';
import 'package:lumen/domain/repositories/result_repository.dart';

/// Loads a student's gamification profile fresh from their results every
/// time - there is nothing to fail here (a student with no results yet
/// just gets a zero profile), so this returns the profile directly
/// rather than a [Result].
class LoadStudentGamificationUseCase {
  LoadStudentGamificationUseCase({
    required ResultRepository resultRepository,
    GamificationCalculator? calculator,
  })  : _results = resultRepository,
        _calculator = calculator ?? const GamificationCalculator();

  final ResultRepository _results;
  final GamificationCalculator _calculator;

  Future<StudentGamificationProfile> call({required String studentId}) async {
    final results = await _results.listForStudent(studentId);
    return _calculator.profileFor(results);
  }
}
