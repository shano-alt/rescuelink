import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class QuickActionsWidget extends StatelessWidget {
  const QuickActionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final actions = [
      {
        'icon': 'map_outlined',
        'label': 'Rescue Map',
        'route': '/map-page',
        'color': AppTheme.secondaryAction,
      },
      {
        'icon': 'notifications_outlined',
        'label': 'Alerts',
        'route': '/notifications-page',
        'color': AppTheme.warningAlert,
      },
      {
        'icon': 'person_outline',
        'label': 'Profile',
        'route': '/profile-page',
        'color': AppTheme.successConfirmation,
      },
      {
        'icon': 'local_hospital_outlined',
        'label': 'First Aid',
        'route': '',
        'color': AppTheme.primaryEmergency,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions', style: theme.textTheme.titleMedium),
        SizedBox(height: 1.h),
        Row(
          children: actions.map((action) {
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  final route = action['route'] as String;
                  if (route.isNotEmpty) {
                    Navigator.of(context, rootNavigator: true).pushNamed(route);
                  }
                },
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 1.w),
                  padding: EdgeInsets.symmetric(vertical: 1.5.h),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: (action['color'] as Color).withValues(
                            alpha: 0.1,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: CustomIconWidget(
                          iconName: action['icon'] as String,
                          color: action['color'] as Color,
                          size: 22,
                        ),
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        action['label'] as String,
                        style: theme.textTheme.labelSmall,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
