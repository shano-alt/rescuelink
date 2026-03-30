import 'package:flutter/material.dart';

import '../../../core/app_export.dart';

class ProfileSettingsWidget extends StatelessWidget {
  const ProfileSettingsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = [
      {
        'icon': 'notifications_outlined',
        'label': 'Notification Preferences',
        'color': AppTheme.secondaryAction,
      },
      {
        'icon': 'lock_outline',
        'label': 'Privacy & Security',
        'color': AppTheme.successConfirmation,
      },
      {
        'icon': 'help_outline',
        'label': 'Help & Support',
        'color': AppTheme.warningAlert,
      },
      {
        'icon': 'info_outline',
        'label': 'About BantayBayan',
        'color': AppTheme.textSecondary,
      },
      {
        'icon': 'logout',
        'label': 'Sign Out',
        'color': AppTheme.primaryEmergency,
      },
    ];

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppTheme.cardShadow,
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: settings.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final setting = settings[index];
          final color = setting['color'] as Color;
          return ListTile(
            leading: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomIconWidget(
                iconName: setting['icon'] as String,
                color: color,
                size: 20,
              ),
            ),
            title: Text(
              setting['label'] as String,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: index == settings.length - 1
                    ? AppTheme.primaryEmergency
                    : null,
                fontWeight: index == settings.length - 1
                    ? FontWeight.w600
                    : null,
              ),
            ),
            trailing: index == settings.length - 1
                ? null
                : CustomIconWidget(
                    iconName: 'chevron_right',
                    color: theme.colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
            onTap: () {
              if (index == settings.length - 1) {
                Navigator.of(
                  context,
                  rootNavigator: true,
                ).pushNamed('/authentication-screen');
              }
            },
          );
        },
      ),
    );
  }
}
