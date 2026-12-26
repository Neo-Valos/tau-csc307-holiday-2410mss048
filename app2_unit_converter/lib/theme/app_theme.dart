import 'package:material_ui/material_ui.dart';

/// Swiss Editorial design tokens for App 2 ("Kunsthalle" palette).
class AppTheme {
  static const Color chalk = Color(0xFFF2F1EC);
  static const Color ink = Color(0xFF111111);
  static const Color blue = Color(0xFF1F3BD8);
  static const Color orange = Color(0xFFFF5A1F);
  static const Color concrete = Color(0xFFD8D5CC);
  static const Color errorRed = Color(0xFFC22B1F);

  /// Inputs sit on a slightly lighter sheet so they read clearly on chalk.
  static const Color fieldFill = Color(0xFFFAF9F5);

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

  /// Flat, sharp-cornered field styling. Labels sit above the field in the
  /// screens, so this only handles the box, hint and error text.
  static InputDecoration fieldDecoration(BuildContext context, {String? hint}) {
    final colors = Theme.of(context).colorScheme;
    final baseBorder = OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: colors.onSurface, width: 2),
    );

    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: fieldFill,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
      border: baseBorder,
      enabledBorder: baseBorder,
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: blue, width: 3),
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: errorRed, width: 2),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: errorRed, width: 3),
      ),
      hintStyle: TextStyle(
        color: colors.onSurface.withValues(alpha: 0.36),
        fontWeight: FontWeight.w500,
        fontSize: 15,
      ),
      errorStyle: const TextStyle(
        color: errorRed,
        fontWeight: FontWeight.w700,
        fontSize: 12.5,
        height: 1.25,
      ),
      errorMaxLines: 2,
    );
  }
}
