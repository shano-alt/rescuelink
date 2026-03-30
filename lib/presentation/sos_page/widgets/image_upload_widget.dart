import 'dart:io' if (dart.library.io) 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ImageUploadWidget extends StatelessWidget {
  final List<XFile> images;
  final VoidCallback onPickImages;
  final VoidCallback onCaptureImage;
  final ValueChanged<int> onRemoveImage;

  const ImageUploadWidget({
    super.key,
    required this.images,
    required this.onPickImages,
    required this.onCaptureImage,
    required this.onRemoveImage,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Evidence Photos (Optional)', style: theme.textTheme.titleMedium),
        SizedBox(height: 1.h),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onCaptureImage,
                icon: CustomIconWidget(
                  iconName: 'camera_alt',
                  color: AppTheme.secondaryAction,
                  size: 18,
                ),
                label: const Text('Camera'),
                style: OutlinedButton.styleFrom(minimumSize: Size(0, 5.5.h)),
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onPickImages,
                icon: CustomIconWidget(
                  iconName: 'photo_library',
                  color: AppTheme.secondaryAction,
                  size: 18,
                ),
                label: const Text('Gallery'),
                style: OutlinedButton.styleFrom(minimumSize: Size(0, 5.5.h)),
              ),
            ),
          ],
        ),
        images.isNotEmpty
            ? Column(
                children: [
                  SizedBox(height: 1.h),
                  SizedBox(
                    height: 12.h,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: images.length,
                      separatorBuilder: (_, __) => SizedBox(width: 2.w),
                      itemBuilder: (context, index) {
                        return Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: kIsWeb
                                  ? Container(
                                      width: 12.h,
                                      height: 12.h,
                                      color: theme.colorScheme.outlineVariant,
                                      child: Center(
                                        child: CustomIconWidget(
                                          iconName: 'image',
                                          color: theme
                                              .colorScheme
                                              .onSurfaceVariant,
                                          size: 32,
                                        ),
                                      ),
                                    )
                                  : Image.file(
                                      File(images[index].path),
                                      width: 12.h,
                                      height: 12.h,
                                      fit: BoxFit.cover,
                                    ),
                            ),
                            Positioned(
                              top: 2,
                              right: 2,
                              child: GestureDetector(
                                onTap: () => onRemoveImage(index),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: AppTheme.primaryEmergency,
                                    shape: BoxShape.circle,
                                  ),
                                  padding: const EdgeInsets.all(2),
                                  child: CustomIconWidget(
                                    iconName: 'close',
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              )
            : const SizedBox.shrink(),
      ],
    );
  }
}
