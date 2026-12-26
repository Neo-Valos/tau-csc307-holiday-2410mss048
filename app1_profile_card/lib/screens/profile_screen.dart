import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/student_profile.dart';
import '../theme/app_theme.dart';
import '../widgets/contact_row.dart';
import '../widgets/id_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onToggleTheme;

  Future<void> _copyToClipboard(
    BuildContext context, {
    required String label,
    required String value,
  }) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          '$label copied',
          style: TextStyle(
            color: isDark ? AppTheme.ink : AppTheme.chalk,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: isDark ? AppTheme.chalk : AppTheme.ink,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        elevation: 0,
        margin: const EdgeInsets.all(16),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final ruleColor = colors.onSurface;
    final accent = isDark ? AppTheme.darkOrange : AppTheme.orange;
    final githubValue = '@${myProfile.githubHandle}';

    final profileSection = _ProfileSection(
      bio: myProfile.bio,
      ruleColor: ruleColor,
      accent: accent,
    );

    final contactSection = _ContactSection(
      ruleColor: ruleColor,
      secondaryRule: colors.outlineVariant,
      trailing: 'Tap to copy',
      children: [
        ContactRow(
          label: 'Email',
          value: myProfile.email,
          onTap: () =>
              _copyToClipboard(context, label: 'Email', value: myProfile.email),
        ),
        _Hairline(color: colors.outlineVariant),
        ContactRow(
          label: 'Phone',
          value: myProfile.phone,
          onTap: () => _copyToClipboard(
            context,
            label: 'Phone number',
            value: myProfile.phone,
          ),
        ),
        _Hairline(color: colors.outlineVariant),
        ContactRow(
          label: 'GitHub',
          value: githubValue,
          onTap: () => _copyToClipboard(
            context,
            label: 'GitHub handle',
            value: githubValue,
          ),
        ),
      ],
    );

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) {
            final isWidePage = viewport.maxWidth >= 720;
            final horizontal = isWidePage ? 32.0 : 20.0;

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontal,
                isWidePage ? 28 : 16,
                horizontal,
                28,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Masthead(
                        isDarkMode: isDarkMode,
                        onToggleTheme: onToggleTheme,
                      ),
                      const SizedBox(height: 14),
                      Container(height: 2, color: ruleColor),
                      const SizedBox(height: 18),
                      const StudentIdCard(student: myProfile),
                      const SizedBox(height: 28),
                      LayoutBuilder(
                        builder: (context, content) {
                          // Bio and contact sit side by side once there is
                          // enough room; otherwise they stack in reading order.
                          final twoColumns = content.maxWidth >= 720;

                          if (twoColumns) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 5, child: profileSection),
                                const SizedBox(width: 32),
                                Expanded(flex: 6, child: contactSection),
                              ],
                            );
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              profileSection,
                              const SizedBox(height: 26),
                              contactSection,
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 30),
                      _Colophon(ruleColor: colors.outlineVariant),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Masthead extends StatelessWidget {
  const _Masthead({required this.isDarkMode, required this.onToggleTheme});

  final bool isDarkMode;
  final ValueChanged<bool> onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final ruleColor = colors.onSurface;

    return Row(
      children: [
        Container(width: 12, height: 12, color: AppTheme.orange),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            'Student ID',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: ruleColor,
              fontSize: 16,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.only(left: 10, right: 2),
          decoration: BoxDecoration(
            border: Border.all(color: ruleColor, width: 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isDarkMode ? 'Dark' : 'Light',
                style: TextStyle(
                  color: ruleColor,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 2),
              Switch(
                key: const Key('themeToggle'),
                value: isDarkMode,
                onChanged: onToggleTheme,
                activeThumbColor: AppTheme.chalk,
                activeTrackColor: AppTheme.blue,
                inactiveThumbColor: AppTheme.ink,
                inactiveTrackColor: AppTheme.concrete,
                trackOutlineColor: WidgetStatePropertyAll(ruleColor),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({
    required this.bio,
    required this.ruleColor,
    required this.accent,
  });

  final String bio;
  final Color ruleColor;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeading(title: 'Profile', ruleColor: ruleColor),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.only(left: 14),
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: accent, width: 4)),
          ),
          child: Text(
            bio,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 19,
              fontWeight: FontWeight.w500,
              height: 1.38,
              letterSpacing: -0.25,
            ),
          ),
        ),
      ],
    );
  }
}

class _ContactSection extends StatelessWidget {
  const _ContactSection({
    required this.ruleColor,
    required this.secondaryRule,
    required this.trailing,
    required this.children,
  });

  final Color ruleColor;
  final Color secondaryRule;
  final String trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeading(
          title: 'Contact',
          ruleColor: ruleColor,
          trailing: Text(
            trailing,
            style: TextStyle(
              color: colors.onSurface.withValues(alpha: 0.5),
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: ruleColor, width: 2),
              bottom: BorderSide(color: ruleColor, width: 2),
            ),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(height: 1, color: color);
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.ruleColor,
    this.trailing,
  });

  final String title;
  final Color ruleColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            color: ruleColor,
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.1,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Container(height: 2, color: ruleColor)),
        if (trailing != null) ...[const SizedBox(width: 12), trailing!],
      ],
    );
  }
}

class _Colophon extends StatelessWidget {
  const _Colophon({required this.ruleColor});

  final Color ruleColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textStyle = TextStyle(
      color: colors.onSurface.withValues(alpha: 0.46),
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(height: 1, color: ruleColor),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('CSC 307', style: textStyle),
            Text('Holiday Practical', style: textStyle),
          ],
        ),
      ],
    );
  }
}
