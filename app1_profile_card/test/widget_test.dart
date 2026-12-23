import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app1_profile_card/data/student_profile.dart';
import 'package:app1_profile_card/main.dart';

void main() {
  testWidgets('shows the student identity card', (tester) async {
    await tester.pumpWidget(const ProfileCardApp());

    expect(find.text(myProfile.fullName), findsOneWidget);
    expect(find.text(myProfile.matricNumber), findsOneWidget);
    expect(find.text(myProfile.department), findsOneWidget);
    expect(find.text(myProfile.level), findsOneWidget);
    expect(find.text(myProfile.initials), findsOneWidget);
  });

  testWidgets('shows bio and contact details', (tester) async {
    await tester.pumpWidget(const ProfileCardApp());

    await tester.scrollUntilVisible(find.text(myProfile.bio), 200);

    expect(find.text('About me'), findsOneWidget);
    expect(find.text(myProfile.bio), findsOneWidget);
    expect(find.text('Contact'), findsOneWidget);
    expect(find.text(myProfile.email), findsOneWidget);
    expect(find.text(myProfile.phone), findsOneWidget);
    expect(find.text('@${myProfile.githubHandle}'), findsOneWidget);
  });

  testWidgets('theme switch toggles between light and dark mode', (
    tester,
  ) async {
    await tester.pumpWidget(const ProfileCardApp());

    MaterialApp app() => tester.widget<MaterialApp>(find.byType(MaterialApp));

    expect(app().themeMode, ThemeMode.light);

    await tester.tap(find.byKey(const Key('themeToggle')));
    await tester.pumpAndSettle();

    expect(app().themeMode, ThemeMode.dark);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

    await tester.tap(find.byKey(const Key('themeToggle')));
    await tester.pumpAndSettle();

    expect(app().themeMode, ThemeMode.light);
  });

  testWidgets('fits a narrow phone screen without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProfileCardApp());
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('themeToggle')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(find.text('GitHub'), 250);
    expect(find.text('@${myProfile.githubHandle}'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
