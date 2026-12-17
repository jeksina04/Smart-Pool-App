import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/domain/model/customer_model/water_test_history_model.dart';

import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class LatestReadingSummaryCard extends StatelessWidget {
  final WaterTestHistoryItem? latestItem;
  const LatestReadingSummaryCard({super.key, this.latestItem});

  @override
  Widget build(BuildContext context) {
    final bool isNormal = latestItem?.isNormal ?? true;
    final String statusText = latestItem?.status ?? (isNormal ? context.getString('all_normal') : context.getString('needs_attention'));
    final List<String> chips = latestItem?.values?.toChipLabels() ?? [] ;

    /// Color coding for the badge
    final Color badgeBg = isNormal ? AppColors.statusGreenBg : AppColors.statusHighBg;
    final Color badgeTextColor = isNormal ? AppColors.inRangeGreen : AppColors.statusHighText;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            (Text(context.getString('latest_readings'),
                style: AppTypography.infoLabel)),

            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(12.r)),
              child: Text(
                statusText,
                style: AppTypography.badgeText.copyWith(color: badgeTextColor)
              ),
            )
          ]),
          12.verticalSpace,
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: chips.map((chipLabel) => _buildReadingChip(chipLabel)).toList(),
          )
        ],
      ),
    );
  }

  Widget _buildReadingChip(String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      height: 24.h,
      decoration: BoxDecoration(
        color: AppColors.newUserMetricPlaceholder,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(label,
          style: AppTypography.badgeText.copyWith(color: AppColors.textGrey)),
    );
  }
}
