import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class EvacuationCentersWidget extends StatelessWidget {
  const EvacuationCentersWidget({super.key});

  final List<Map<String, dynamic>> _centers = const [
    {
      'name': 'Rizal High School Gym',
      'address': 'Mandaluyong City',
      'capacity': '500 persons',
      'status': 'Open',
      'distance': '1.2 km',
      'image':
          'https://img.rocket.new/generatedImages/rocket_gen_img_1100a4ce2-1773124450080.png',
      'semanticLabel':
          'Large gymnasium building with open doors serving as evacuation center',
    },
    {
      'name': 'Barangay Hall Covered Court',
      'address': 'Pasig City',
      'capacity': '200 persons',
      'status': 'Open',
      'distance': '2.5 km',
      'image':
          'https://img.rocket.new/generatedImages/rocket_gen_img_1e37754c1-1773124507038.png',
      'semanticLabel': 'Community covered court used as emergency shelter',
    },
    {
      'name': 'San Juan Sports Complex',
      'address': 'San Juan City',
      'capacity': '800 persons',
      'status': 'Full',
      'distance': '4.1 km',
      'image':
          'https://img.rocket.new/generatedImages/rocket_gen_img_1b6443a88-1773124449806.png',
      'semanticLabel':
          'Large sports complex building used as evacuation center',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Evacuation Centers', style: theme.textTheme.titleMedium),
            TextButton(
              onPressed: () {},
              child: Text(
                'View All',
                style: TextStyle(color: AppTheme.secondaryAction),
              ),
            ),
          ],
        ),
        SizedBox(height: 0.5.h),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _centers.length,
          separatorBuilder: (_, __) => SizedBox(height: 1.h),
          itemBuilder: (context, index) {
            final center = _centers[index];
            final isOpen = center['status'] == 'Open';
            return Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                    ),
                    child: CustomImageWidget(
                      imageUrl: center['image'] as String,
                      width: 20.w,
                      height: 10.h,
                      fit: BoxFit.cover,
                      semanticLabel: center['semanticLabel'] as String,
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 1.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            center['name'] as String,
                            style: theme.textTheme.titleSmall,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          Text(
                            center['address'] as String,
                            style: theme.textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 0.5.h),
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 2.w,
                                  vertical: 0.3.h,
                                ),
                                decoration: BoxDecoration(
                                  color: isOpen
                                      ? AppTheme.successConfirmation.withValues(
                                          alpha: 0.1,
                                        )
                                      : AppTheme.primaryEmergency.withValues(
                                          alpha: 0.1,
                                        ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  center['status'] as String,
                                  style: TextStyle(
                                    color: isOpen
                                        ? AppTheme.successConfirmation
                                        : AppTheme.primaryEmergency,
                                    fontSize: 9.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              SizedBox(width: 2.w),
                              Flexible(
                                child: Text(
                                  '${center['distance']} · ${center['capacity']}',
                                  style: theme.textTheme.labelSmall,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 2.w),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
