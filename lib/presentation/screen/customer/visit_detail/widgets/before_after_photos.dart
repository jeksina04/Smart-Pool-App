import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../data/api/api_constants.dart';
import '../../../../../domain/model/customer_model/visit_detail_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class BeforeAfterPhotos extends StatelessWidget {
  final List<VisitPhotoModel> photos;
  final Function(int) onPhotoTap;

  const BeforeAfterPhotos({
    super.key,
    required this.photos,
    required this.onPhotoTap,
  });

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) return const SizedBox.shrink();

    return Row(
      children: List.generate(photos.length, (index) {
        final photo = photos[index];
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index == photos.length - 1 ? 0 : 12.w,
            ),
            child: GestureDetector(
              onTap: () => onPhotoTap(index),
              child: _buildItem(photo),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildItem(VisitPhotoModel photo) {
    final rawUrl = photo.url ?? photo.playbackUrl;
    String fullUrl = '';
    if (rawUrl != null && rawUrl.trim().isNotEmpty) {
      final raw = rawUrl.trim();
      if (raw.startsWith('http://') || raw.startsWith('https://')) {
        fullUrl = raw;
      } else {
        fullUrl = '$baseUrl${raw.startsWith('/') ? '' : '/'}$raw';
      }
    }

    return Container(
      height: 120.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        color: AppColors.infoBannerBg,
      ),
      child: Stack(
        children: [
          if (fullUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: Image.network(
                fullUrl,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildPlaceholder(photo.label),
              ),
            )
          else
            _buildPlaceholder(photo.label),
          Positioned(
            bottom: 8.h,
            left: 8.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: AppColors.darkNavy,
                borderRadius: BorderRadius.circular(6.r),
              ),
              child: Text(
                photo.label.toUpperCase(),
                style: AppTypography.cardValueLarge.copyWith(
                  fontSize: 10.sp,
                  color: AppColors.white,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder(String label) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primaryBlue.withOpacity(0.2),
            AppColors.primaryBlue.withOpacity(0.5),
          ],
        ),
      ),
      child: Center(
        child: Text(
          label.toUpperCase(),
          style: AppTypography.cardValueLarge.copyWith(
            fontSize: 13.sp,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}

/*import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../domain/model/customer_model/visit_detail_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class BeforeAfterPhotos extends StatelessWidget {
  final List<VisitPhotoModel> photos;
  final Function(int) onPhotoTap;

  const BeforeAfterPhotos({
    super.key,
    required this.photos,
    required this.onPhotoTap,
  });

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) return const SizedBox.shrink();

    return Row(
      children: List.generate(photos.length, (index) {
        final photo = photos[index];
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index == photos.length - 1 ? 0 : 12.w,
            ),
            child: GestureDetector(
              onTap: () => onPhotoTap(index),
              child: _buildItem(photo),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildItem(VisitPhotoModel photo) {
    final photoUrl = photo.url ?? photo.playbackUrl;
    return Container(
      height: 120.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        color: AppColors.infoBannerBg,
      ),
      child: Stack(
        children: [
          if (photoUrl != null && photoUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: Image.network(
                photoUrl,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildPlaceholder(photo.label),
              ),
            )
          else
            _buildPlaceholder(photo.label),
          Positioned(
            bottom: 8.h,
            left: 8.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: AppColors.darkNavy,
                borderRadius: BorderRadius.circular(6.r),
              ),
              child: Text(
                photo.label,
                style: AppTypography.cardValueLarge.copyWith(
                  fontSize: 10.sp,
                  color: AppColors.white,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder(String label) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primaryBlue.withOpacity(0.2),
            AppColors.primaryBlue.withOpacity(0.5),
          ],
        ),
      ),
      child: Center(
        child: Text(
          label,
          style: AppTypography.cardValueLarge.copyWith(
            fontSize: 13.sp,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}*/