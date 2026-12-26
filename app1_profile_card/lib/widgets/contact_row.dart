import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// A ruled contact row built on [ListTile]: label on the left, value in the
/// middle, copy glyph on the right. Tapping the row copies the value.
class ContactRow extends StatelessWidget {
  const ContactRow({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
        horizontalTitleGap: 0,
        minLeadingWidth: 0,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        splashColor: (isDark ? AppTheme.darkOrange : AppTheme.orange)
            .withValues(alpha: 0.16),
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 72,
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  label,
                  style: TextStyle(
                    color: colors.onSurface.withValues(alpha: 0.55),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                  letterSpacing: -0.1,
                ),
              ),
            ),
          ],
        ),
        trailing: Tooltip(
          message: 'Copy $label',
          child: Icon(
            Icons.copy_rounded,
            size: 16,
            color: colors.onSurface.withValues(alpha: 0.42),
          ),
        ),
      ),
    );
  }
}
