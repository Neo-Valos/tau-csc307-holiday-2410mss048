import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../theme/app_theme.dart';

/// One ruled row in the course table: flat grade block, title, units/points
/// and an optional remove button.
class CourseTile extends StatelessWidget {
  const CourseTile({super.key, required this.course, this.onRemove});

  final Course course;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (badgeColor, badgeText) = _gradePalette(course.grade);

    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        horizontalTitleGap: 12,
        minLeadingWidth: 0,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        leading: Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          color: badgeColor,
          child: Text(
            course.grade.label,
            style: TextStyle(
              color: badgeText,
              fontSize: 19,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
        ),
        title: Text(
          course.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            '${course.creditUnits} units  •  '
            '${course.qualityPoints.toStringAsFixed(1)} quality points',
            style: TextStyle(
              color: colors.onSurface.withValues(alpha: 0.6),
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        trailing: onRemove == null
            ? null
            : Tooltip(
                message: 'Remove ${course.title}',
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: colors.onSurface.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                  child: IconButton(
                    onPressed: onRemove,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 36,
                      height: 36,
                    ),
                    icon: Icon(
                      Icons.close_rounded,
                      color: colors.onSurface,
                      size: 18,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

(Color, Color) _gradePalette(Grade grade) {
  return switch (grade) {
    Grade.a => (AppTheme.blue, AppTheme.chalk),
    Grade.b => (AppTheme.ink, AppTheme.chalk),
    Grade.c => (AppTheme.orange, AppTheme.ink),
    Grade.d || Grade.e => (AppTheme.concrete, AppTheme.ink),
    Grade.f => (AppTheme.errorRed, AppTheme.chalk),
  };
}
