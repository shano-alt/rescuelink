import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class QuickAccessGridWidget extends StatelessWidget {
  final VoidCallback onEvacuationTap;
  final VoidCallback onHotlineTap;

  const QuickAccessGridWidget({
    super.key,
    required this.onEvacuationTap,
    required this.onHotlineTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final List<Map<String, dynamic>> evacuationCenters = [
      {
        'name': 'Rizal Elementary School',
        'distance': '0.8 km',
        'capacity': '500 pax',
        'status': 'Open',
        'image':
            'https://img.rocket.new/generatedImages/rocket_gen_img_15f6f2f1d-1773124449695.png',
        'semanticLabel':
            'School building with Philippine flag, serving as evacuation center',
      },
      {
        'name': 'Barangay Hall Gym',
        'distance': '1.2 km',
        'capacity': '300 pax',
        'status': 'Open',
        'image':
            'https://img.rocket.new/generatedImages/rocket_gen_img_10ccc36f8-1773124452660.png',
        'semanticLabel':
            'Government building gymnasium used as emergency shelter',
      },
    ];

    final List<Map<String, dynamic>> hotlines = [
      {'name': 'NDRRMC Hotline', 'number': '911', 'icon': 'emergency'},
      {'name': 'PNP Emergency', 'number': '117', 'icon': 'local_police'},
      {'name': 'BFP Fire', 'number': '160', 'icon': 'local_fire_department'},
      {'name': 'Red Cross', 'number': '143', 'icon': 'medical_services'},
    ];

    final List<Map<String, dynamic>> safetyTips = [
      {
        'tip': 'During a typhoon, stay indoors and away from windows.',
        'icon': 'home',
      },
      {
        'tip': 'Keep emergency kit ready: water, food, flashlight, first aid.',
        'icon': 'backpack',
      },
      {
        'tip': 'Know your evacuation route and nearest evacuation center.',
        'icon': 'directions_run',
      },
    ];

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Evacuation Centers
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 3.w),
            child: Text(
              'Nearby Evacuation Centers',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(height: 1.h),
          SizedBox(
            height: 18.h,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              scrollDirection: Axis.horizontal,
              itemCount: evacuationCenters.length,
              separatorBuilder: (_, __) => SizedBox(width: 3.w),
              itemBuilder: (context, index) {
                final center = evacuationCenters[index];
                return GestureDetector(
                  onTap: onEvacuationTap,
                  child: Container(
                    width: 55.w,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: AppTheme.cardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(14),
                          ),
                          child: CustomImageWidget(
                            imageUrl: center['image'] as String,
                            width: 55.w,
                            height: 9.h,
                            fit: BoxFit.cover,
                            semanticLabel: center['semanticLabel'] as String,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(2.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                center['name'] as String,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                              SizedBox(height: 0.3.h),
                              Row(
                                children: [
                                  CustomIconWidget(
                                    iconName: 'location_on',
                                    color: AppTheme.secondaryAction,
                                    size: 12,
                                  ),
                                  SizedBox(width: 1.w),
                                  Text(
                                    center['distance'] as String,
                                    style: theme.textTheme.labelSmall,
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 1.5.w,
                                      vertical: 0.2.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.successConfirmation
                                          .withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      center['status'] as String,
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: AppTheme.successConfirmation,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 2.h),

          // Emergency Hotlines
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 3.w),
            child: Text(
              'Emergency Hotlines',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(height: 1.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 3.w),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 3.w,
                mainAxisSpacing: 1.5.h,
                childAspectRatio: 3.2,
              ),
              itemCount: hotlines.length,
              itemBuilder: (context, index) {
                final hotline = hotlines[index];
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onHotlineTap();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: AppTheme.cardShadow,
                      border: Border.all(
                        color: theme.colorScheme.outline,
                        width: 1,
                      ),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 3.w),
                    child: Row(
                      children: [
                        CustomIconWidget(
                          iconName: hotline['icon'] as String,
                          color: AppTheme.primaryEmergency,
                          size: 20,
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                hotline['name'] as String,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.onSurface,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                              Text(
                                hotline['number'] as String,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppTheme.secondaryAction,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 2.h),

          // Safety Tips
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 3.w),
            child: Text(
              'Safety Tips',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(height: 1.h),
          SizedBox(
            height: 10.h,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              scrollDirection: Axis.horizontal,
              itemCount: safetyTips.length,
              separatorBuilder: (_, __) => SizedBox(width: 3.w),
              itemBuilder: (context, index) {
                final tip = safetyTips[index];
                return Container(
                  width: 65.w,
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.secondaryAction.withOpacity(0.08),
                        AppTheme.secondaryAction.withOpacity(0.02),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.secondaryAction.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      CustomIconWidget(
                        iconName: tip['icon'] as String,
                        color: AppTheme.secondaryAction,
                        size: 22,
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Text(
                          tip['tip'] as String,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 2.h), // extra bottom padding
        ],
      ),
    );
  }
}