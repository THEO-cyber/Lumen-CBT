import 'package:lumen/domain/entities/grade_scale.dart';

/// Resolves a [School.gradeScaleId] to its [GradeScale] (FR-RS-06). Only
/// the two built-in scales ship in this release; a school-authored custom
/// scale editor is a follow-up.
class GradeScaleRegistry {
  const GradeScaleRegistry();

  static final Map<String, GradeScale> _builtIn = {
    for (final scale in [GradeScale.gceAToU(), GradeScale.francophoneTwenty()])
      scale.id: scale,
  };

  GradeScale resolve(String gradeScaleId) =>
      _builtIn[gradeScaleId] ?? GradeScale.gceAToU();

  List<GradeScale> get all => _builtIn.values.toList(growable: false);
}
