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
  });

  testWidgets('CGPA form rejects missing or negative credit units', (
    tester,
  ) async {
    await tester.pumpWidget(const UnitConverterApp());

    await tester.tap(find.text('CGPA'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('addCourseButton')));
    await tester.pumpAndSettle();
    expect(find.text('Enter credit units'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('creditsInput')), '-3');
    await tester.tap(find.byKey(const Key('addCourseButton')));
    await tester.pumpAndSettle();
    expect(find.text('Credit units must be positive'), findsOneWidget);
    expect(find.text('0 added'), findsOneWidget);
  });
}
