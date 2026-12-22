import 'package:material_ui/material_ui.dart';

/// Colours and base styling for the profile app.
class AppTheme {
  static const Color _teal = Color(0xFF0B5D52);
  static const Color _amber = Color(0xFFD08A2E);
  static const Color _paper = Color(0xFFF4F1E9);
  static const Color _ink = Color(0xFF182321);

  static ThemeData get light {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: _teal,
          brightness: Brightness.light,
        ).copyWith(
          primary: _teal,
          secondary: _amber,
          surface: const Color(0xFFFFFDF8),
          onSurface: _ink,
          outlineVariant: const Color(0xFFDDD6C8),
        );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: _paper,
      dividerColor: scheme.outlineVariant,
    );
  }
}
