import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import '../theme/app_theme.dart';

/// The editorial "ID sheet": initials tile, level, department, a large
/// left-aligned name and a flat blue matric band. Everything sits inside a
/// sharp 2 px frame instead of a rounded gradient card.
class StudentIdCard extends StatelessWidget {
  const StudentIdCard({super.key, required this.student});

  final StudentProfile student;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final ruleColor = colors.onSurface;

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(border: Border.all(color: ruleColor, width: 2)),
      padding: const EdgeInsets.all(2),
      child: LayoutBuilder(
        builder: (context, outer) {
          final isWide = outer.maxWidth >= 680;

          return Padding(
            padding: EdgeInsets.all(isWide ? 26 : 16),
            child: Builder(
              builder: (context) {
                // The inner width decides how large the name can comfortably
                // be without ever pushing a long surname past the frame.
                final innerWidth = outer.maxWidth - (isWide ? 56 : 36);
                final isSmall = innerWidth < 300;
                final nameSize = isWide ? 64.0 : (isSmall ? 37.0 : 42.0);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _InitialsTile(
                          initials: student.initials,
                          size: isWide ? 132 : 96,
                        ),
                        SizedBox(width: isWide ? 24 : 14),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(top: isWide ? 6 : 2),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _LevelTag(level: student.level),
                                SizedBox(height: isWide ? 14 : 10),
                                Text(
                                  student.department,
                                  style: TextStyle(
                                    color: colors.onSurface,
                                    fontSize: isWide ? 20 : 15.5,
                                    fontWeight: FontWeight.w700,
                                    height: 1.2,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: isWide ? 28 : 20),
                    Text(
                      student.fullName,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: nameSize,
                        fontWeight: FontWeight.w900,
                        height: 0.98,
                        letterSpacing: isWide ? -2.6 : -1.5,
                      ),
                    ),
                    SizedBox(height: isWide ? 26 : 20),
                    _MatricBand(matricNumber: student.matricNumber),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _InitialsTile extends StatelessWidget {
  const _InitialsTile({required this.initials, required this.size});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Profile avatar',
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                color: AppTheme.blue,
                alignment: Alignment.center,
                padding: EdgeInsets.all(size * 0.08),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    initials,
                    maxLines: 1,
                    style: TextStyle(
                      color: AppTheme.chalk,
                      fontSize: size * 0.35,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.2,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ),
            // One small orange square gives the tile a print-registration feel.
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: size * 0.19,
                height: size * 0.19,
                color: AppTheme.orange,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelTag extends StatelessWidget {
  const _LevelTag({required this.level});

  final String level;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.orange,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      child: Text(
        level,
        style: const TextStyle(
          color: AppTheme.ink,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          height: 1.05,
        ),
      ),
    );
  }
}

class _MatricBand extends StatelessWidget {
  const _MatricBand({required this.matricNumber});

  final String matricNumber;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppTheme.blue,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Row(
        children: [
          Text(
            'Matric no.',
            style: TextStyle(
              color: AppTheme.chalk.withValues(alpha: 0.82),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              matricNumber,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppTheme.chalk,
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
