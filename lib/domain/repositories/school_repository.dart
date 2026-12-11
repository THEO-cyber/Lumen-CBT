import 'package:lumen/domain/entities/school.dart';

abstract class SchoolRepository {
  Future<School?> getSchool();
  Future<void> saveSchool(School school);

  Future<AcademicSession?> getActiveSession();
  Future<void> createSession(AcademicSession session);
  Future<List<AcademicSession>> listSessions();
}
