import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app2_unit_converter/main.dart';

void main() {
  testWidgets('temperature converter updates the result', (tester) async {
    await tester.pumpWidget(const UnitConverterApp());

    expect(find.text('Convert anything'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('converterInput')), '100');
    await tester.tap(find.byKey(const Key('convertButton')));
    await tester.pumpAndSettle();

    expect(find.text('212 °F'), findsWidgets);
    expect(find.text('100 °C  →  212 °F'), findsOneWidget);
  });

  testWidgets('empty input shows a validation message', (tester) async {
    await tester.pumpWidget(const UnitConverterApp());

    await tester.enterText(find.byKey(const Key('converterInput')), '');
    await tester.tap(find.byKey(const Key('convertButton')));
    await tester.pumpAndSettle();

    expect(find.text('Enter a value to convert'), findsOneWidget);
    expect(find.text('Waiting for a number'), findsOneWidget);
  });

  testWidgets('length and weight categories convert correctly', (tester) async {
    await tester.pumpWidget(const UnitConverterApp());

    await tester.tap(find.text('Length'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('converterInput')), '1');
    await tester.tap(find.byKey(const Key('convertButton')));
    await tester.pumpAndSettle();
    expect(find.text('1 m  →  3.28084 ft'), findsOneWidget);

    await tester.tap(find.text('Weight'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('converterInput')), '10');
    await tester.tap(find.byKey(const Key('convertButton')));
    await tester.pumpAndSettle();
    expect(find.text('10 kg  →  22.046226 lb'), findsOneWidget);
  });

  testWidgets('a course can be added to the CGPA list', (tester) async {
    await tester.pumpWidget(const UnitConverterApp());

    await tester.tap(find.text('CGPA'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('courseTitleInput')),
      'CSC 307',
    );
    await tester.enterText(find.byKey(const Key('creditsInput')), '3');
    await tester.tap(find.byKey(const Key('addCourseButton')));
    await tester.pumpAndSettle();

    expect(find.text('CSC 307'), findsOneWidget);
    expect(find.text('3 units  •  15.0 quality points'), findsOneWidget);
    expect(find.text('1 added'), findsOneWidget);
    // The form should be clean after a successful add, not showing an error
    // on the freshly cleared credit field.
    expect(find.text('Enter credit units'), findsNothing);
  });

  testWidgets('CGPA form rejects invalid credit units', (tester) async {
    await tester.pumpWidget(const UnitConverterApp());

    await tester.tap(find.text('CGPA'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('addCourseButton')));
    await tester.pumpAndSettle();
    expect(find.text('Enter credit units'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('creditsInput')), '-3');
    await tester.ensureVisible(find.byKey(const Key('addCourseButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('addCourseButton')));
    await tester.pumpAndSettle();
    expect(find.text('Credit units must be greater than 0'), findsOneWidget);

    // A decimal like 0.5 must not be silently turned into "05" (5 units).
    await tester.enterText(find.byKey(const Key('creditsInput')), '0.5');
    await tester.ensureVisible(find.byKey(const Key('addCourseButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('addCourseButton')));
    await tester.pumpAndSettle();
    expect(find.text('Use a whole number'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('creditsInput')), '13');
    await tester.ensureVisible(find.byKey(const Key('addCourseButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('addCourseButton')));
    await tester.pumpAndSettle();
    expect(find.text('Max 12 units per course'), findsOneWidget);
    expect(find.text('0 added'), findsOneWidget);
  });

  testWidgets('converter rejects negative length and below absolute zero', (
    tester,
  ) async {
    await tester.pumpWidget(const UnitConverterApp());

    await tester.enterText(find.byKey(const Key('converterInput')), '-300');
    await tester.tap(find.byKey(const Key('convertButton')));
    await tester.pumpAndSettle();
    expect(find.text('That is below absolute zero'), findsOneWidget);
    expect(find.text('Waiting for a number'), findsOneWidget);

    await tester.tap(find.text('Length'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('converterInput')), '-5');
    await tester.tap(find.byKey(const Key('convertButton')));
    await tester.pumpAndSettle();
    expect(find.text('Length cannot be negative'), findsOneWidget);
    expect(find.text('Waiting for a number'), findsOneWidget);
  });

  testWidgets('CGPA recalculates when courses are added and removed', (
    tester,
  ) async {
    await tester.pumpWidget(const UnitConverterApp());

    await tester.tap(find.text('CGPA'));
    await tester.pumpAndSettle();

    // First course: 3 units, grade A -> quality points 15.
    await tester.enterText(
      find.byKey(const Key('courseTitleInput')),
      'CSC 301',
    );
    await tester.enterText(find.byKey(const Key('creditsInput')), '3');
    await tester.tap(find.byKey(const Key('addCourseButton')));
    await tester.pumpAndSettle();
    expect(find.text('5.00'), findsOneWidget);

    // Let the "added" SnackBar disappear so it does not cover the button.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Second course: 3 units, grade C -> (15 + 9) / 6 = 4.00.
    await tester.enterText(
      find.byKey(const Key('courseTitleInput')),
      'CSC 302',
    );
    await tester.enterText(find.byKey(const Key('creditsInput')), '3');
    await tester.tap(find.byKey(const Key('gradeDropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('C  ·  3.0').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('addCourseButton')));
    await tester.pumpAndSettle();
    expect(find.text('4.00'), findsOneWidget);

    // Removing the A course leaves 3 units at C -> 3.00.
    await tester.ensureVisible(find.byTooltip('Remove CSC 301'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove CSC 301'));
    await tester.pumpAndSettle();
    expect(find.text('3.00'), findsOneWidget);
    expect(find.text('CSC 301'), findsNothing);
  });

  testWidgets('CGPA list survives switching between tabs', (tester) async {
    await tester.pumpWidget(const UnitConverterApp());

    await tester.tap(find.text('CGPA'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('courseTitleInput')),
      'CSC 307',
    );
    await tester.enterText(find.byKey(const Key('creditsInput')), '3');
    await tester.tap(find.byKey(const Key('addCourseButton')));
    await tester.pumpAndSettle();
    expect(find.text('CSC 307'), findsOneWidget);

    await tester.tap(find.text('Converter'));
    await tester.pumpAndSettle();
    expect(find.text('Convert anything'), findsOneWidget);

    await tester.tap(find.text('CGPA'));
    await tester.pumpAndSettle();
    expect(find.text('CSC 307'), findsOneWidget);
    expect(find.text('5.00'), findsOneWidget);
  });

  testWidgets('both tabs fit a narrow phone screen without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UnitConverterApp());
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('CGPA'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byKey(const Key('creditsInput')), '-3');
    await tester.ensureVisible(find.byKey(const Key('addCourseButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('addCourseButton')));
    await tester.pumpAndSettle();
    expect(find.text('Credit units must be greater than 0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
