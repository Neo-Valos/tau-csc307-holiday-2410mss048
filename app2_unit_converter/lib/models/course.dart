/// Grade scale used by the CGPA calculator (5.0 weighting).
enum Grade {
  a('A', 5.0),
  b('B', 4.0),
  c('C', 3.0),
  d('D', 2.0),
  e('E', 1.0),
  f('F', 0.0);

  const Grade(this.label, this.points);

  final String label;
  final double points;
}

/// One course entry: a title, its credit units and the grade earned.
class Course {
  Course({
    required String title,
    required this.creditUnits,
    required this.grade,
  }) : title = title.trim().isEmpty ? 'Untitled course' : title.trim();

  final String title;
  final int creditUnits;
  final Grade grade;

  /// Credit units multiplied by the grade point (e.g. 3 units × 5.0 = 15.0).
  double get qualityPoints => creditUnits * grade.points;
}
