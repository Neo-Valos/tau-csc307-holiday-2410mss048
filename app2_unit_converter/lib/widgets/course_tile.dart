import 'package:material_ui/material_ui.dart';

import '../models/course.dart';

/// A single row in the course list. Shows the grade, units and quality points.
class CourseTile extends StatelessWidget {
  const CourseTile({super.key, required this.course, this.onRemove});

  final Course course;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = _gradeColor(course.grade, colors);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
      leading: Container(
        width: 42,
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Text(
          course.grade.label,
          style: TextStyle(
            color: accent,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      title: Text(
        course.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${course.creditUnits} units  •  '
        '${course.qualityPoints.toStringAsFixed(1)} quality points',
        style: TextStyle(
          color: colors.onSurface.withValues(alpha: 0.6),
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: onRemove == null
          ? null
          : Tooltip(
              message: 'Remove ${course.title}',
              child: IconButton(
                onPressed: onRemove,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: colors.error.withValues(alpha: 0.8),
                  size: 21,
                ),
              ),
            ),
    );
  }
}

Color _gradeColor(Grade grade, ColorScheme colors) {
  return switch (grade) {
    Grade.a => const Color(0xFF1E8E6E),
    Grade.b => const Color(0xFF2B6CB0),
    Grade.c => const Color(0xFFB7791F),
    Grade.d => const Color(0xFFC05621),
    Grade.e => const Color(0xFF9C4221),
    Grade.f => colors.error,
  };
}
