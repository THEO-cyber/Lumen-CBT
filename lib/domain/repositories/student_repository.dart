import 'package:lumen/domain/entities/student_account.dart';
import 'package:lumen/domain/entities/user_account.dart';

abstract class StudentRepository {
  Future<StudentAccount?> findByExamNumber(String examNumber);
  Future<StudentAccount?> findByUserId(String userId);
  Future<bool> examNumberExists(String examNumber);

  /// Inserts the [UserAccount] and [StudentProfile] rows as one unit.
  Future<void> create(StudentAccount account);
  Future<void> updateProfile(StudentProfile profile);
  Future<List<StudentAccount>> listByClass(String classId);

  /// Every active student account, for school-wide statistics.
  Future<List<StudentAccount>> listAll();
}
