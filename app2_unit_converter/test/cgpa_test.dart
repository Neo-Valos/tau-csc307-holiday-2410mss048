import 'package:flutter_test/flutter_test.dart';

import 'package:app2_unit_converter/models/course.dart';
import 'package:app2_unit_converter/utils/cgpa.dart';

void main() {
  group('Grade scale', () {
    test('maps A to F onto the 5.0 scale', () {
      expect(Grade.a.points, 5.0);
      expect(Grade.b.points, 4.0);
      expect(Grade.c.points, 3.0);
      expect(Grade.d.points, 2.0);
      expect(Grade.e.points, 1.0);
      expect(Grade.f.points, 0.0);
    });
  });

  group('Course', () {
    test('trims the title and falls back when it is blank', () {
      expect(
        Course(title: '  CSC 307  ', creditUnits: 3, grade: Grade.a).title,
        'CSC 307',
      );
      expect(
        Course(title: '   ', creditUnits: 2, grade: Grade.b).title,
        'Untitled course',
      );
    });

    test('calculates quality points as units times grade point', () {
      final course = Course(title: 'CSC 301', creditUnits: 3, grade: Grade.b);
      expect(course.qualityPoints, 12.0);
    });
  });

  group('calculateGpa', () {
    test('returns 0 when there are no courses', () {
      expect(calculateGpa([]), 0);
      expect(totalCreditUnits([]), 0);
      expect(totalQualityPoints([]), 0);
    });

    test('a single A in a 3-unit course gives 5.00', () {
      final courses = [
        Course(title: 'CSC 301', creditUnits: 3, grade: Grade.a),
      ];

      expect(calculateGpa(courses), closeTo(5.0, 1e-9));
      expect(totalCreditUnits(courses), 3);
      expect(totalQualityPoints(courses), 15.0);
    });

    test('weights grades by credit units', () {
      // 3 units × 5.0 = 15.0, 2 units × 3.0 = 6.0, 1 unit × 0.0 = 0.0
      // Total = 21.0 / 6 units = 3.50
      final courses = [
        Course(title: 'CSC 301', creditUnits: 3, grade: Grade.a),
        Course(title: 'CSC 302', creditUnits: 2, grade: Grade.c),
        Course(title: 'CSC 303', creditUnits: 1, grade: Grade.f),
      ];

      expect(totalCreditUnits(courses), 6);
      expect(totalQualityPoints(courses), 21.0);
      expect(calculateGpa(courses), closeTo(3.5, 1e-9));
    });

    test('gives the same GPA when a course is removed', () {
      final courses = [
        Course(title: 'CSC 301', creditUnits: 3, grade: Grade.a),
        Course(title: 'CSC 302', creditUnits: 3, grade: Grade.c),
      ];
      expect(calculateGpa(courses), closeTo(4.0, 1e-9));

      courses.removeAt(0);
      expect(calculateGpa(courses), closeTo(3.0, 1e-9));
    });

    test('all F grades give 0.00 even with many units', () {
      final courses = [
        Course(title: 'CSC 301', creditUnits: 4, grade: Grade.f),
        Course(title: 'CSC 302', creditUnits: 2, grade: Grade.f),
      ];

      expect(calculateGpa(courses), 0);
      expect(totalCreditUnits(courses), 6);
    });
  });
}
