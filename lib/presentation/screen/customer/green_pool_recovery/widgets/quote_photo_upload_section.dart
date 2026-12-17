import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class QuotePhotoUploadSection extends StatelessWidget {
  final int photosRequired;
  final List<File> selectedPhotos;
  final bool isUploading;
  final ValueChanged<File> onPhotoPicked;
  final ValueChanged<int> onRemovePhoto;

  const QuotePhotoUploadSection({
    super.key,
    required this.photosRequired,
    this.selectedPhotos = const [],
    this.isUploading = false,
    required this.onPhotoPicked,
    required this.onRemovePhoto,
  });

  Future<void> _pickImage(BuildContext context) async {
    final picker = ImagePicker();

    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20.r),
        ),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 4.h,
                ),
                leading: SvgPicture.asset(
                  AppAssets.icCamera,
                  width: 28.w,
                  height: 32.h,
                ),
                title: Text(
                  context.getString('take_photo'),
                  style: AppTypography.sectionHeader,
                ),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
              const Divider(
                height: 1,
                color: AppColors.dividerColor,
              ),
              ListTile(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 4.h,
                ),
                leading: SvgPicture.asset(
                  AppAssets.icPhotos,
                  width: 28.w,
                  height: 32.h,
                ),
                title: Text(
                  context.getString('choose_from_gallery'),
                  style: AppTypography.sectionHeader,
                ),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;

    final XFile? image = await picker.pickImage(
      source: source,
      imageQuality: 85,
    );

    if (image != null) {
      onPhotoPicked(File(image.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    final reqLabel = photosRequired > 0
        ? context.getString('required_photos')
        : ' (optional)';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: AppTypography.inputLabel,
            children: [
              TextSpan(text: context.getString('photos_required_for_quote')),
              TextSpan(
                text: reqLabel,
                style: AppTypography.inputLabel.copyWith(
                  color: selectedPhotos.length < photosRequired
                      ? AppColors.notificationAlertText
                      : AppColors.primaryBlue,
                ),
              ),
            ],
          ),
        ),
        10.verticalSpace,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              // Thumbnails for selected photos with delete button
              ...List.generate(selectedPhotos.length, (index) {
                final file = selectedPhotos[index];
                return Padding(
                  padding: EdgeInsets.only(right: 12.w),
                  child: Stack(
                    children: [
                      Container(
                        width: 88.w,
                        height: 88.w,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16.r),
                          image: DecorationImage(
                            image: FileImage(file),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 4.h,
                        right: 4.w,
                        child: GestureDetector(
                          onTap: () => onRemovePhoto(index),
                          child: Container(
                            padding: EdgeInsets.all(4.w),
                            decoration: const BoxDecoration(
                              color: AppColors.darkNavy,
                              shape: BoxShape.circle,
                            ),
                            child: SvgPicture.asset(
                              AppAssets.icClose,
                              width: 12.w,
                              colorFilter: const ColorFilter.mode(
                                AppColors.white,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),

              // Uploading progress indicator
              if (isUploading) ...[
                Container(
                  width: 88.w,
                  height: 88.w,
                  margin: EdgeInsets.only(right: 12.w),
                  decoration: BoxDecoration(
                    color: AppColors.newUserMetricPlaceholder,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: const Center(child: CircularProgressIndicator()),
                ),
              ],

              // Add Photo Tile
              GestureDetector(
                onTap: () => _pickImage(context),
                child: DottedBorder(
                  options: RoundedRectDottedBorderOptions(
                    color: AppColors.photoUploadBorderColor,
                    strokeWidth: 1.2,
                    dashPattern: const [4, 3],
                    radius: Radius.circular(16.r),
                    padding: EdgeInsets.zero,
                  ),
                  child: SizedBox(
                    width: 88.w,
                    height: 88.w,
                    child: Center(child: SvgPicture.asset(AppAssets.icCamera)),
                  ),
                ),
              ),
            ],
          ),
        ),
        8.verticalSpace,
        Text(
          context.getString('pool_photo_guidelines'),
          style: AppTypography.verifyNoticeText,
        ),
      ],
    );
  }
}