import 'package:equatable/equatable.dart';

/// A class/form, e.g. "Form 4A" (FR-SA-02).
class SchoolClass extends Equatable {
  const SchoolClass({
    required this.id,
    required this.name,
    required this.level,
    required this.sessionId,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String level;
  final String sessionId;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, name, level, sessionId, createdAt];
}

class Subject extends Equatable {
  const Subject({
    required this.id,
    required this.name,
    required this.code,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String code;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, name, code, createdAt];
}

/// Join record granting a teacher permission over one subject within one
/// class, backing the "Teacher: own subjects" rows in the permission table.
class TeacherSubject extends Equatable {
  const TeacherSubject({
    required this.id,
    required this.teacherId,
    required this.subjectId,
    required this.classId,
  });

  final String id;
  final String teacherId;
  final String subjectId;
  final String classId;

  @override
  List<Object?> get props => [id, teacherId, subjectId, classId];
}

/// A topic tag within a subject, used for randomised draw-by-topic
/// (FR-EX-06) and the topic-breakdown result view (FR-RS-04).
class Topic extends Equatable {
  const Topic({
    required this.id,
    required this.subjectId,
    required this.name,
    this.studyTip,
  });

  final String id;
  final String subjectId;
  final String name;
  final String? studyTip;

  @override
  List<Object?> get props => [id, subjectId, name, studyTip];
}
