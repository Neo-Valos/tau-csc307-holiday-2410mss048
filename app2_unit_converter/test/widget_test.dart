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
}
