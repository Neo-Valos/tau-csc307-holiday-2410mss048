import 'package:material_ui/material_ui.dart';

/// Light theme for the toolkit. Deep blue for actions, warm orange for
/// highlights, and soft off-white cards on a pale blue-grey background.
class AppTheme {
  static const Color _indigo = Color(0xFF2B4C8C);
  static const Color _orange = Color(0xFFE07A3F);
  static const Color _cloud = Color(0xFFF2F5FB);
  static const Color _ink = Color(0xFF172033);

  static ThemeData get light {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: _indigo,
          brightness: Brightness.light,
        ).copyWith(
          primary: _indigo,
          onPrimary: Colors.white,
          secondary: _orange,
          onSecondary: const Color(0xFF2D1608),
          tertiary: const Color(0xFF1E8E6E),
          surface: Colors.white,
          onSurface: _ink,
          outlineVariant: const Color(0xFFDCE3F0),
        );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: _cloud,
      dividerColor: scheme.outlineVariant,
    );
  }

  /// Shared decoration for the text fields so both tabs look consistent.
  static InputDecoration fieldDecoration(
    BuildContext context, {
    required String label,
    String? hint,
    IconData? icon,
  }) {
    final colors = Theme.of(context).colorScheme;
    final roundedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: colors.outlineVariant),
    );

    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon, size: 20),
      prefixIconColor: colors.onSurface.withValues(alpha: 0.48),
      filled: true,
      fillColor: const Color(0xFFF7F9FD),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: roundedBorder,
      enabledBorder: roundedBorder,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.primary, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.error, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.error, width: 1.8),
      ),
      labelStyle: TextStyle(
        color: colors.onSurface.withValues(alpha: 0.62),
        fontWeight: FontWeight.w600,
        fontSize: 13.5,
      ),
      floatingLabelStyle: TextStyle(
        color: colors.primary,
        fontWeight: FontWeight.w700,
      ),
      hintStyle: TextStyle(
        color: colors.onSurface.withValues(alpha: 0.36),
        fontWeight: FontWeight.w500,
      ),
      errorStyle: const TextStyle(fontWeight: FontWeight.w600),
      errorMaxLines: 2,
    );
  }
}
