import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../data/api/api_constants.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class PhotoDisplayCard extends StatelessWidget {
  final Map<String, dynamic> photoData;

  const PhotoDisplayCard({super.key, required this.photoData});

  @override
  Widget build(BuildContext context) {
    final String? rawUrl = photoData['url']?.toString();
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
      margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: AppColors.darkNavy,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18.r),
        child: fullUrl.isNotEmpty
            ? Image.network(
          fullUrl,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                    loadingProgress.expectedTotalBytes!
                    : null,
                color: AppColors.white,
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) => _buildErrorPlaceholder(),
        )
            : _buildErrorPlaceholder(),
      ),
    );
  }

  Widget _buildErrorPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.broken_image_rounded, size: 48.w, color: AppColors.white.withOpacity(0.5)),
          8.verticalSpace,
          Text(
            'Photo unavailable',
            style: AppTypography.infoText.copyWith(color: AppColors.white.withOpacity(0.7)),
          ),
        ],
      ),
    );
  }
}

/*import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../util/app_typography.dart';

class PhotoDisplayCard extends StatelessWidget {
  final Map<String, dynamic> photoData;

  const PhotoDisplayCard({super.key, required this.photoData});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 400.h,
      width: 369.w,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18.r),
          // Gradient placeholder representing the image with overlay text
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade200, Colors.blue.shade400],
          ),
        ),
        child: Center(
          child: Text(
            "${photoData['label']} · ${photoData['time']}",
            style: AppTypography.cardValueLarge.copyWith(fontSize: 20.sp),
          ),
        ),
      ),
    );
  }
}*/