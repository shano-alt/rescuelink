import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class LocationWidget extends StatelessWidget {
  final Position? position;
  final bool isFetching;
  final String? error;
  final VoidCallback onRetry;

  const LocationWidget({
    super.key,
    required this.position,
    required this.isFetching,
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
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
            children: [
              CustomIconWidget(
                iconName: 'location_on',
                color: AppTheme.primaryEmergency,
                size: 22,
              ),
              SizedBox(width: 2.w),
              Text('GPS Location', style: theme.textTheme.titleSmall),
              const Spacer(),
              isFetching
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppTheme.secondaryAction,
                      ),
                    )
                  : GestureDetector(
                      onTap: onRetry,
                      child: CustomIconWidget(
                        iconName: 'refresh',
                        color: AppTheme.secondaryAction,
                        size: 20,
                      ),
                    ),
            ],
          ),
          SizedBox(height: 1.h),
          isFetching
              ? Text(
                  'Fetching your location...',
                  style: theme.textTheme.bodySmall,
                )
              : error != null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      error!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.primaryEmergency,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    TextButton(
                      onPressed: onRetry,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                )
              : position != null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'check_circle',
                          color: AppTheme.successConfirmation,
                          size: 16,
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          'Location captured',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.successConfirmation,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      'Lat: ${position!.latitude.toStringAsFixed(6)}, Lng: ${position!.longitude.toStringAsFixed(6)}',
                      style: theme.textTheme.bodySmall,
                    ),
                    Text(
                      'Accuracy: ±${position!.accuracy.toStringAsFixed(1)}m',
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                )
              : Text(
                  'Location not available',
                  style: theme.textTheme.bodySmall,
                ),
        ],
      ),
    );
  }
}
