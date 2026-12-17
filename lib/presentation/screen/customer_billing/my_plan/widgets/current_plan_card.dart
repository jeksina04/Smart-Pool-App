import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../domain/model/customer_model/customer_plan_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class CurrentPlanCard extends StatelessWidget {
  final ContractPlanModel? contract;
  const CurrentPlanCard({super.key, this.contract});

  @override
  Widget build(BuildContext context) {
    final planTitle = contract?.displayName ?? '';
    final summary = contract?.formattedSummary ?? '';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        gradient: const LinearGradient(
          colors: AppColors.waterQualityGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.getString('current_plan'),
            style: AppTypography.waterQualityLabel,
          ),
          4.verticalSpace,
          Text(
            planTitle,
            style: AppTypography.cardValueLarge,
          ),
          4.verticalSpace,
          Text(
            summary,
            style: AppTypography.infoText,
          ),
        ],
      ),
    );
  }
}