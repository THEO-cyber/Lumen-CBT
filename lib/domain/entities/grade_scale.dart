import 'package:equatable/equatable.dart';

/// One band of a grade scale, e.g. "80% and above -> A, pass".
/// Bands are evaluated highest-first; [minPercentage] is inclusive.
class GradeBand extends Equatable {
  const GradeBand({
    required this.minPercentage,
    required this.label,
    required this.isPass,
  });

  final double minPercentage;
  final String label;
  final bool isPass;

  @override
  List<Object?> get props => [minPercentage, label, isPass];
}

/// FR-RS-06: the grade scale is configurable per school. Bands must be
/// supplied sorted by [GradeBand.minPercentage] descending and cover down
/// to 0 (the lowest band's minPercentage should be 0).
class GradeScale extends Equatable {
  GradeScale({required this.id, required this.name, required List<GradeBand> bands})
      : bands = List.unmodifiable(
          [...bands]..sort((a, b) => b.minPercentage.compareTo(a.minPercentage)),
        ) {
    if (this.bands.isEmpty) {
      throw ArgumentError('A grade scale needs at least one band');
    }
  }

  final String id;
  final String name;
  final List<GradeBand> bands;

  GradeBand bandFor(double percentage) {
    for (final band in bands) {
      if (percentage >= band.minPercentage) return band;
    }
    return bands.last;
  }

  static GradeScale gceAToU() => GradeScale(
        id: 'gce-a-u',
        name: 'GCE A to U',
        bands: const [
          GradeBand(minPercentage: 80, label: 'A', isPass: true),
          GradeBand(minPercentage: 70, label: 'B', isPass: true),
          GradeBand(minPercentage: 60, label: 'C', isPass: true),
          GradeBand(minPercentage: 50, label: 'D', isPass: true),
          GradeBand(minPercentage: 40, label: 'E', isPass: true),
          GradeBand(minPercentage: 0, label: 'U', isPass: false),
        ],
      );

  static GradeScale francophoneTwenty() => GradeScale(
        id: 'fr-0-20',
        name: '0 to 20',
        bands: const [
          GradeBand(minPercentage: 90, label: '18-20', isPass: true),
          GradeBand(minPercentage: 70, label: '14-17.9', isPass: true),
          GradeBand(minPercentage: 50, label: '10-13.9', isPass: true),
          GradeBand(minPercentage: 0, label: '0-9.9', isPass: false),
        ],
      );

  @override
  List<Object?> get props => [id, name, bands];
}
