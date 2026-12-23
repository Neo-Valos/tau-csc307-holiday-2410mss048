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
          onPrimary: Colors.white,
          secondary: _amber,
          onSecondary: const Color(0xFF2B1D07),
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

  static ThemeData get dark {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: _teal,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFF74D9C3),
          onPrimary: const Color(0xFF032B25),
          secondary: const Color(0xFFF0B45A),
          onSecondary: const Color(0xFF2A1B04),
          surface: const Color(0xFF15221F),
          onSurface: const Color(0xFFE8F1ED),
          outlineVariant: const Color(0xFF2E423C),
        );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF0B1412),
      dividerColor: scheme.outlineVariant,
    );
  }
}
