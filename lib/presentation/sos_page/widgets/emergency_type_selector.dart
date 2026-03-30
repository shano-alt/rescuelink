import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class EmergencyTypeSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const EmergencyTypeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  static const List<Map<String, dynamic>> _types = [
    {'label': 'Medical', 'icon': 'local_hospital', 'color': 0xFFD32F2F},
    {'label': 'Fire', 'icon': 'local_fire_department', 'color': 0xFFF57C00},
    {'label': 'Flood', 'icon': 'water', 'color': 0xFF1976D2},
    {'label': 'Earthquake', 'icon': 'crisis_alert', 'color': 0xFF795548},
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _types.map((type) {
        final isSelected = selected == type['label'];
        final color = Color(type['color'] as int);
        return Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 1.w),
            child: GestureDetector(
              onTap: () => onChanged(type['label'] as String),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(vertical: 1.5.h),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withValues(alpha: 0.15)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? color : AppTheme.borderSubtle,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    CustomIconWidget(
                      iconName: type['icon'] as String,
                      color: isSelected ? color : AppTheme.textSecondary,
                      size: 6.w,
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      type['label'] as String,
                      style: TextStyle(
                        fontSize: 8.sp,
                        color: isSelected ? color : AppTheme.textSecondary,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
