import 'dart:io' if (dart.library.io) 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ImageUploaderWidget extends StatelessWidget {
  final List<XFile> images;
  final VoidCallback onPickCamera;
  final VoidCallback onPickGallery;
  final ValueChanged<int> onRemove;

  const ImageUploaderWidget({
    super.key,
    required this.images,
    required this.onPickCamera,
    required this.onPickGallery,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onPickCamera,
                icon: CustomIconWidget(
                  iconName: 'camera_alt',
                  color: AppTheme.secondaryAction,
                  size: 4.w,
                ),
                label: Text('Camera', style: TextStyle(fontSize: 10.sp)),
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onPickGallery,
                icon: CustomIconWidget(
                  iconName: 'photo_library',
                  color: AppTheme.secondaryAction,
                  size: 4.w,
                ),
                label: Text('Gallery', style: TextStyle(fontSize: 10.sp)),
              ),
            ),
          ],
        ),
        images.isNotEmpty
            ? SizedBox(
                height: 12.h,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: images.length,
                  separatorBuilder: (_, __) => SizedBox(width: 2.w),
                  padding: EdgeInsets.only(top: 1.h),
                  itemBuilder: (context, index) {
                    return Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: kIsWeb
                              ? Container(
                                  width: 12.h,
                                  height: 11.h,
                                  color: AppTheme.borderSubtle,
                                  child: Center(
                                    child: CustomIconWidget(
                                      iconName: 'image',
                                      color: AppTheme.textSecondary,
                                      size: 6.w,
                                    ),
                                  ),
                                )
                              : Image.file(
                                  File(images[index].path),
                                  width: 12.h,
                                  height: 11.h,
                                  fit: BoxFit.cover,
                                ),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: GestureDetector(
                            onTap: () => onRemove(index),
                            child: Container(
                              width: 5.w,
                              height: 5.w,
                              decoration: const BoxDecoration(
                                color: AppTheme.primaryEmergency,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: CustomIconWidget(
                                  iconName: 'close',
                                  color: Colors.white,
                                  size: 3.w,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              )
            : const SizedBox.shrink(),
      ],
    );
  }
}
