import 'package:flutter_test/flutter_test.dart';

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
}
