import '../models/course.dart';

/// Credit-weighted GPA/CGPA: total quality points divided by total units.
double calculateGpa(List<Course> courses) {
  final units = totalCreditUnits(courses);
  if (units == 0) return 0;
  return totalQualityPoints(courses) / units;
}

int totalCreditUnits(List<Course> courses) {
  return courses.fold(0, (sum, course) => sum + course.creditUnits);
}

double totalQualityPoints(List<Course> courses) {
  return courses.fold(0.0, (sum, course) => sum + course.qualityPoints);
}
