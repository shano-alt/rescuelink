import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class LocationFetcherWidget extends StatelessWidget {
  final Position? position;
  final bool isFetching;
  final VoidCallback onFetch;

  const LocationFetcherWidget({
    super.key,
    required this.position,
    required this.isFetching,
    required this.onFetch,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Row(
        children: [
          Container(
            width: 10.w,
            height: 10.w,
            decoration: BoxDecoration(
              color: position != null
                  ? AppTheme.successConfirmation.withValues(alpha: 0.1)
                  : AppTheme.secondaryAction.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: 'location_on',
                color: position != null
                    ? AppTheme.successConfirmation
                    : AppTheme.secondaryAction,
                size: 5.w,
              ),
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: position != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Location Captured',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: AppTheme.successConfirmation,
                        ),
                      ),
                      Text(
                        'Lat: ${position!.latitude.toStringAsFixed(6)}\nLng: ${position!.longitude.toStringAsFixed(6)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  )
                : Text(
                    'Location not yet captured',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
          ),
          isFetching
              ? SizedBox(
                  width: 5.w,
                  height: 5.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppTheme.secondaryAction,
                  ),
                )
              : TextButton(
                  onPressed: onFetch,
                  child: Text(
                    position != null ? 'Refresh' : 'Fetch',
                    style: TextStyle(
                      color: AppTheme.secondaryAction,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}
