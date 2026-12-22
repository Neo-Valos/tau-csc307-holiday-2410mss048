import 'package:material_ui/material_ui.dart';

import 'screens/profile_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const ProfileCardApp());
}

class ProfileCardApp extends StatelessWidget {
  const ProfileCardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Profile Card',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const ProfileScreen(),
    );
  }
}
