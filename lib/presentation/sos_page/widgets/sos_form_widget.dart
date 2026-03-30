import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class SosFormWidget extends StatelessWidget {
  final String selectedEmergencyType;
  final List<String> emergencyTypes;
  final ValueChanged<String?> onEmergencyTypeChanged;
  final TextEditingController detailsController;

  const SosFormWidget({
    super.key,
    required this.selectedEmergencyType,
    required this.emergencyTypes,
    required this.onEmergencyTypeChanged,
    required this.detailsController,
  });

  IconData _getEmergencyIcon(String type) {
    switch (type) {
      case 'Medical':
        return Icons.local_hospital;
      case 'Fire':
        return Icons.local_fire_department;
      case 'Flood':
        return Icons.water;
      case 'Earthquake':
        return Icons.crisis_alert;
      default:
        return Icons.warning_amber;
    }
  }

  Color _getEmergencyColor(String type) {
    switch (type) {
      case 'Medical':
        return AppTheme.primaryEmergency;
      case 'Fire':
        return AppTheme.warningAlert;
      case 'Flood':
        return AppTheme.secondaryAction;
      case 'Earthquake':
        return const Color(0xFF795548);
      default:
        return AppTheme.primaryEmergency;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Emergency Type', style: theme.textTheme.titleMedium),
        SizedBox(height: 1.h),
        Row(
          children: emergencyTypes.map((type) {
            final isSelected = selectedEmergencyType == type;
            final color = _getEmergencyColor(type);
            return Expanded(
              child: GestureDetector(
                onTap: () => onEmergencyTypeChanged(type),
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 1.w),
                  padding: EdgeInsets.symmetric(vertical: 1.2.h),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? color.withValues(alpha: 0.15)
                        : theme.cardColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? color : theme.colorScheme.outline,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        _getEmergencyIcon(type),
                        color: isSelected
                            ? color
                            : theme.colorScheme.onSurfaceVariant,
                        size: 22,
                      ),
                      SizedBox(height: 0.3.h),
                      Text(
                        type,
                        style: TextStyle(
                          fontSize: 9.sp,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: isSelected
                              ? color
                              : theme.colorScheme.onSurfaceVariant,
                        ),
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
        SizedBox(height: 2.h),
        Text('Incident Details', style: theme.textTheme.titleMedium),
        SizedBox(height: 1.h),
        TextFormField(
          controller: detailsController,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Describe the emergency situation in detail...',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }
}
