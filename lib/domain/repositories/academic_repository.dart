import 'package:lumen/domain/entities/academic.dart';

abstract class AcademicRepository {
  Future<void> createClass(SchoolClass schoolClass);
  Future<SchoolClass?> findClassById(String id);
  Future<List<SchoolClass>> listClasses({String? sessionId});

  Future<void> createSubject(Subject subject);
  Future<Subject?> findSubjectById(String id);
  Future<List<Subject>> listSubjects();

  Future<void> assignTeacherSubject(TeacherSubject link);
  Future<List<TeacherSubject>> listTeacherSubjects(String teacherId);

  /// Subject ids a teacher may author/mark for, used to scope the
  /// "Teacher: own subjects" permission rows.
  Future<Set<String>> subjectIdsForTeacher(String teacherId);

  Future<void> createTopic(Topic topic);
  Future<List<Topic>> listTopics(String subjectId);
}
