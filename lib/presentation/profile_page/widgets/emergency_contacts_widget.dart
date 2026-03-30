import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class EmergencyContactsWidget extends StatelessWidget {
  final List<Map<String, dynamic>> contacts;
  const EmergencyContactsWidget({super.key, required this.contacts});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CustomIconWidget(
                    iconName: 'contact_emergency',
                    color: AppTheme.warningAlert,
                    size: 22,
                  ),
                  SizedBox(width: 2.w),
                  Text('Emergency Contacts', style: theme.textTheme.titleSmall),
                ],
              ),
              TextButton.icon(
                onPressed: () {},
                icon: CustomIconWidget(
                  iconName: 'add',
                  color: AppTheme.secondaryAction,
                  size: 16,
                ),
                label: const Text('Add'),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
                  minimumSize: Size.zero,
                ),
              ),
            ],
          ),
          const Divider(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: contacts.length,
            separatorBuilder: (_, __) => SizedBox(height: 1.h),
            itemBuilder: (context, index) {
              final contact = contacts[index];
              return Row(
                children: [
                  Container(
                    width: 10.w,
                    height: 10.w,
                    decoration: BoxDecoration(
                      color: AppTheme.warningAlert.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: CustomIconWidget(
                        iconName: 'person',
                        color: AppTheme.warningAlert,
                        size: 22,
                      ),
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          contact['name'] as String,
                          style: theme.textTheme.titleSmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${contact['relationship']} · ${contact['phone']}',
                          style: theme.textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: CustomIconWidget(
                      iconName: 'phone',
                      color: AppTheme.successConfirmation,
                      size: 20,
                    ),
                    onPressed: () {},
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
