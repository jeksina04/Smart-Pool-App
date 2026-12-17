import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../domain/model/customer_model/visit_detail_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class ReadingsTakenSection extends StatelessWidget {
  final List<VisitReadingModel> readings;

  const ReadingsTakenSection({super.key, required this.readings});

  @override
  Widget build(BuildContext context) {
    if (readings.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.getString('readings_taken'), style: AppTypography.infoLabel),
          12.verticalSpace,
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: readings.map((r) => _buildReadingChip(r)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildReadingChip(VisitReadingModel reading) {
    final bool isOut = reading.isOutOfRange == true;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: isOut ? AppColors.notificationRed.withOpacity(0.15) : AppColors.newUserMetricPlaceholder,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        reading.chipLabel,
        style: AppTypography.latestReadings.copyWith(
          color: isOut ? AppColors.notificationAlertText : null,
        ),
      ),
    );
  }
}