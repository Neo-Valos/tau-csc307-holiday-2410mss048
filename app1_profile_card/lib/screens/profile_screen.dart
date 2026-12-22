import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/student_profile.dart';
import '../widgets/contact_tile.dart';
import '../widgets/id_card.dart';
import '../widgets/section_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _copyToClipboard(
    BuildContext context, {
    required String label,
    required String value,
  }) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('$label copied to clipboard'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final githubValue = '@${myProfile.githubHandle}';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.school_rounded,
                          color: Colors.white,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'STUDENT PROFILE',
                            style: TextStyle(
                              color: colors.primary,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.8,
                            ),
                          ),
                          Text(
                            'My digital ID',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const StudentIdCard(student: myProfile),
                  const SizedBox(height: 18),
                  SectionCard(
                    title: 'About me',
                    icon: Icons.auto_stories_outlined,
                    child: Text(
                      myProfile.bio,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        height: 1.65,
                        color: colors.onSurface.withValues(alpha: 0.82),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SectionCard(
                    title: 'Contact',
                    icon: Icons.alternate_email_rounded,
                    trailing: Text(
                      'Tap to copy',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurface.withValues(alpha: 0.48),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: Column(
                      children: [
                        ContactTile(
                          label: 'Email',
                          value: myProfile.email,
                          icon: Icons.mail_outline_rounded,
                          accent: colors.primary,
                          onTap: () => _copyToClipboard(
                            context,
                            label: 'Email',
                            value: myProfile.email,
                          ),
                        ),
                        Divider(height: 1, color: colors.outlineVariant),
                        ContactTile(
                          label: 'Phone',
                          value: myProfile.phone,
                          icon: Icons.call_outlined,
                          accent: colors.secondary,
                          onTap: () => _copyToClipboard(
                            context,
                            label: 'Phone number',
                            value: myProfile.phone,
                          ),
                        ),
                        Divider(height: 1, color: colors.outlineVariant),
                        ContactTile(
                          label: 'GitHub',
                          value: githubValue,
                          icon: Icons.code_rounded,
                          accent: isDark
                              ? const Color(0xFF9CC4FF)
                              : const Color(0xFF33618F),
                          onTap: () => _copyToClipboard(
                            context,
                            label: 'GitHub handle',
                            value: githubValue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
