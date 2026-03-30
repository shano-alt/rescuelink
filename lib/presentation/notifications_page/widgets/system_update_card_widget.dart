import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SystemUpdateCardWidget extends StatelessWidget {
  final Map<String, dynamic> update;
  const SystemUpdateCardWidget({super.key, required this.update});

  Map<String, dynamic> _getStatusConfig(String status) {
    switch (status) {
      case 'dispatched':
        return {
          'icon': 'local_shipping',
          'color': AppTheme.warningAlert,
          'label': 'Dispatched',
        };
      case 'received':
        return {
          'icon': 'mark_email_read',
          'color': AppTheme.secondaryAction,
          'label': 'Received',
        };
      case 'resolved':
        return {
          'icon': 'check_circle',
          'color': AppTheme.successConfirmation,
          'label': 'Resolved',
        };
      case 'info':
        return {
          'icon': 'info_outline',
          'color': AppTheme.textSecondary,
          'label': 'Info',
        };
      default:
        return {
          'icon': 'notifications',
          'color': AppTheme.secondaryAction,
          'label': 'Update',
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isRead = update['isRead'] as bool;
    final status = update['status'] as String;
    final config = _getStatusConfig(status);
    final color = config['color'] as Color;

    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: isRead ? theme.cardColor : color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isRead
              ? theme.colorScheme.outline
              : color.withValues(alpha: 0.3),
        ),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: CustomIconWidget(
              iconName: config['icon'] as String,
              color: color,
              size: 22,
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
                        update['title'] as String,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: isRead
                              ? FontWeight.w500
                              : FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 2.w,
                        vertical: 0.2.h,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        config['label'] as String,
                        style: TextStyle(
                          color: color,
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 0.3.h),
                Text(
                  update['body'] as String,
                  style: theme.textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 0.5.h),
                Text(
                  update['time'] as String,
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
