import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import '../../../../../util/water_metric_formatter.dart';
import '../../../../service/navigation.dart';

class WaterQualityCard extends StatelessWidget {
  final bool isNewUser;
  final String statusText;
  final String? completedAt;

  const WaterQualityCard({
    super.key,
    required this.isNewUser,
    required this.statusText,
    this.completedAt,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isNewUser ? null : () => Navigator.pushNamed(context, Routes.poolHealth),
      child: Container(
        height: 232.h,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isNewUser
                ? AppColors.newUserWaterQualityGradient
                : AppColors.waterQualityGradient,
          ),
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.getString('water_quality'),
              style: AppTypography.waterQualityLabel,
            ),
            4.verticalSpace,
            Text(
              isNewUser ? context.getString('no_readings_yet') : statusText,
              style: isNewUser ? AppTypography.noReadingsYet : AppTypography.cardValueLarge,
              maxLines: 2,
              softWrap: true,
            ),
            4.verticalSpace,
            Text(
              isNewUser
                  ? context.getString('first_visit_notice')
                  : context.getString(
                'last_checked_day',
                {'day': WaterMetricFormatter.formatDate(completedAt)},
              ),
              style: AppTypography.infoText,
            ),
            const Spacer(),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white.withOpacity(.35)),
                ),
                child: SvgPicture.asset(
                  isNewUser ? AppAssets.icFlask : AppAssets.icHeart,
                  colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}