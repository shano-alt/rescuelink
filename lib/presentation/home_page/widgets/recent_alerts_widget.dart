import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class RecentAlertsWidget extends StatelessWidget {
  const RecentAlertsWidget({super.key});

  static final List<Map<String, dynamic>> _alerts = [
    {
      'title': 'Typhoon Carina Update',
      'message': 'Signal No. 1 raised in Metro Manila. Prepare emergency kits.',
      'time': '10 mins ago',
      'type': 'warning',
      'icon': 'thunderstorm',
    },
    {
      'title': 'Flood Advisory',
      'message':
          'Marikina River water level rising. Residents near riverbanks advised to evacuate.',
      'time': '35 mins ago',
      'type': 'danger',
      'icon': 'water',
    },
    {
      'title': 'Rescue Team Deployed',
      'message': 'BFP Team 3 dispatched to Batasan Hills area. ETA 15 minutes.',
      'time': '1 hr ago',
      'type': 'info',
      'icon': 'directions_car',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _alerts.length,
      separatorBuilder: (_, __) => SizedBox(height: 1.h),
      itemBuilder: (context, index) {
        return _AlertCard(alert: _alerts[index]);
      },
    );
  }
}

class _AlertCard extends StatelessWidget {
  final Map<String, dynamic> alert;
  const _AlertCard({required this.alert});

  Color _getColor(String type) {
    switch (type) {
      case 'warning':
        return AppTheme.warningAlert;
      case 'danger':
        return AppTheme.primaryEmergency;
      default:
        return AppTheme.secondaryAction;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _getColor(alert['type'] as String);

    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: color, width: 4)),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 9.w,
            height: 9.w,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: alert['icon'] as String,
                color: color,
                size: 4.5.w,
              ),
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        alert['title'] as String,
                        style: theme.textTheme.titleSmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      alert['time'] as String,
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
                SizedBox(height: 0.5.h),
                Text(
                  alert['message'] as String,
                  style: theme.textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
