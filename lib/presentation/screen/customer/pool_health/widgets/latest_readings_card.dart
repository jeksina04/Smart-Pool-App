import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ez_localization/ez_localization.dart';
import '../../../../../domain/model/customer_model/pool_health_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class LatestReadingsCard extends StatelessWidget {
  final List<PoolHealthReadingModel> readings;
  final VoidCallback? onReadingTap;

  const LatestReadingsCard({super.key, required this.readings, this.onReadingTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 0, 16.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.getString('latest_readings'), style: AppTypography.infoLabel),
          12.verticalSpace,
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: readings.map((r) {
              final bool isOut = r.isOutOfRange ?? false;
              return GestureDetector(
                onTap: onReadingTap,
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: isOut
                        ? AppColors.notificationRed.withOpacity(0.1)
                        : AppColors.newUserMetricPlaceholder,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    "${r.label ?? r.parameterCode} ${r.value}${r.unit ?? ''}",
                    style: AppTypography.latestReadings.copyWith(
                      color: isOut ? AppColors.notificationAlertText : null,
                    ),
                  ),
                ),
              );
            }).toList(),
          )
        ],
      ),
    );
  }
}