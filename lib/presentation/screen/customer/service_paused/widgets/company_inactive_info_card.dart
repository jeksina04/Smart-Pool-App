import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

/// A card widget that displays company inactive information..
class CompanyInactiveInfoCard extends StatelessWidget {
  final String? heading;
  final String? body;

  const CompanyInactiveInfoCard({
    super.key,
    this.heading,
    this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading ?? context.getString('what_this_means_for_you'),
            style: AppTypography.companyNameText,
          ),
          8.verticalSpace,
          Text(
            body ?? context.getString('company_inactive_message'),
            style: AppTypography.infoLabel,
          ),
        ],
      ),
    );
  }
}