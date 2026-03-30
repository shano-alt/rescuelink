import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/app_export.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DisasterStatusWidget extends StatelessWidget {
  final List disasters;
  final String lastUpdated;
  final Position? userPosition;

  const DisasterStatusWidget({
    super.key,
    required this.disasters,
    required this.lastUpdated,
    required this.userPosition,
  });

  Color getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'high':
        return AppTheme.warningAlert;
      case 'medium':
        return AppTheme.secondaryAction;
      case 'low':
        return AppTheme.successConfirmation;
      default:
        return Colors.grey;
    }
  }

  String getIcon(String type) {
    final t = type.toLowerCase();
    if (t.contains('flood')) return 'water';
    if (t.contains('earthquake')) return 'crisis_alert';
    if (t.contains('typhoon')) return 'storm';
    return 'warning';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
        border: Border.all(color: theme.colorScheme.outline, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CustomIconWidget(
                    iconName: 'cloud_outlined',
                    color: AppTheme.secondaryAction,
                    size: 20,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Disaster Status',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.4.h),
                decoration: BoxDecoration(
                  color: AppTheme.primaryEmergency.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryEmergency,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      'LIVE',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppTheme.primaryEmergency,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 1.5.h),

          // DISASTER LIST
          disasters.isEmpty
              ? const Text("No nearby active disasters")
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: disasters.length,
                  separatorBuilder: (_, __) => SizedBox(height: 1.h),
                  itemBuilder: (context, index) {
                    final data = disasters[index];

                    final type = data['type'] ?? "Unknown";
                    final description = data['description'] ?? "No description";
                    final severity = data['severity'] ?? "low";
                    final color = getSeverityColor(severity);

                    // CALCULATE DISTANCE
                    double? distanceKm;
                    final loc = data['location'];
                    if (userPosition != null && loc != null) {
                      double? lat;
                      double? lng;

                      if (loc is GeoPoint) {
                        lat = loc.latitude;
                        lng = loc.longitude;
                      } else if (loc is Map<String, dynamic>) {
                        lat = loc['latitude'];
                        lng = loc['longitude'];
                      }

                      if (lat != null && lng != null) {
                        distanceKm = Geolocator.distanceBetween(
                                userPosition!.latitude,
                                userPosition!.longitude,
                                lat,
                                lng) /
                            1000;
                      }
                    }

                    return Row(
                      children: [
                        Container(
                          width: 9.w,
                          height: 9.w,
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: CustomIconWidget(
                              iconName: getIcon(type),
                              color: color,
                              size: 20,
                            ),
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                type,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                distanceKm != null
                                    ? "$description • ${distanceKm.toStringAsFixed(1)} km away"
                                    : description,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.3.h),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            severity.toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
          SizedBox(height: 1.5.h),
          Divider(color: theme.colorScheme.outline, height: 1),
          SizedBox(height: 1.h),

          // LAST UPDATED
          Row(
            children: [
              CustomIconWidget(
                iconName: 'update',
                color: theme.colorScheme.onSurfaceVariant,
                size: 14,
              ),
              SizedBox(width: 1.w),
              Text(
                'Last updated: $lastUpdated',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}