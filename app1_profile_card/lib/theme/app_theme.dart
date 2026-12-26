import 'package:material_ui/material_ui.dart';

/// Swiss Editorial design tokens for App 1 ("Kunsthalle" palette).
///
/// The fixed print colours (blue, orange, chalk, ink) are used for flat
/// colour blocks in both themes, while [light] and [dark] expose the right
/// text/rule colours through [ThemeData.colorScheme].
class AppTheme {
  static const Color chalk = Color(0xFFF2F1EC);
  static const Color ink = Color(0xFF111111);
  static const Color blue = Color(0xFF1F3BD8);
  static const Color orange = Color(0xFFFF5A1F);
  static const Color concrete = Color(0xFFD8D5CC);
  static const Color errorRed = Color(0xFFC22B1F);

  static const Color darkBackground = Color(0xFF0F1012);
  static const Color darkSurface = Color(0xFF18191B);
  static const Color darkRule = Color(0xFF2E2F33);
  static const Color darkBlue = Color(0xFF7C8CFF);
  static const Color darkOrange = Color(0xFFFF7A45);
  static const Color darkError = Color(0xFFFF8A7A);

  static ThemeData get light {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: blue,
          brightness: Brightness.light,
        ).copyWith(
          primary: blue,
          onPrimary: chalk,
          secondary: orange,
          onSecondary: ink,
          surface: chalk,
          onSurface: ink,
          outline: ink,
          outlineVariant: concrete,
          error: errorRed,
          onError: chalk,
        );

    return ThemeData(
      fontFamily: 'Archivo',
      colorScheme: scheme,
      scaffoldBackgroundColor: chalk,
      dividerColor: concrete,
    );
  }

  static ThemeData get dark {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: blue,
          brightness: Brightness.dark,
        ).copyWith(
          primary: darkBlue,
          onPrimary: darkBackground,
          secondary: darkOrange,
          onSecondary: ink,
          surface: darkSurface,
          onSurface: chalk,
          outline: chalk,
          outlineVariant: darkRule,
          error: darkError,
          onError: darkBackground,
        );

    return ThemeData(
      fontFamily: 'Archivo',
      colorScheme: scheme,
      scaffoldBackgroundColor: darkBackground,
      dividerColor: darkRule,
    );
  }
}
