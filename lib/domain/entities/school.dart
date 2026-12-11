import 'package:equatable/equatable.dart';

/// The single-tenant school profile created by the setup wizard
/// (FR-AUTH-01). Release 1 supports exactly one [School] per installation.
class School extends Equatable {
  const School({
    required this.id,
    required this.name,
    required this.gradeScaleId,
    required this.locale,
    this.logoPath,
    this.motto,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String gradeScaleId;

  /// BCP-47 locale tag, e.g. "en" or "fr" (section 2.4 bilingual constraint).
  final String locale;
  final String? logoPath;
  final String? motto;
  final DateTime createdAt;
  final DateTime updatedAt;

  School copyWith({
    String? name,
    String? gradeScaleId,
    String? locale,
    String? logoPath,
    String? motto,
    DateTime? updatedAt,
  }) =>
      School(
        id: id,
        name: name ?? this.name,
        gradeScaleId: gradeScaleId ?? this.gradeScaleId,
        locale: locale ?? this.locale,
        logoPath: logoPath ?? this.logoPath,
        motto: motto ?? this.motto,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  @override
  List<Object?> get props =>
      [id, name, gradeScaleId, locale, logoPath, motto, createdAt, updatedAt];
}

/// An academic session/year, e.g. "2025/2026". Classes belong to a session.
class AcademicSession extends Equatable {
  const AcademicSession({
    required this.id,
    required this.name,
    required this.isActive,
    required this.createdAt,
  });

  final String id;
  final String name;
  final bool isActive;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, name, isActive, createdAt];
}
