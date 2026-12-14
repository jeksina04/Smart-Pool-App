import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ez_localization/ez_localization.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class WhatThisMeansCard extends StatelessWidget {
  final String explanation;
  const WhatThisMeansCard({super.key, required this.explanation});

  @override
  Widget build(BuildContext context) {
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
          Text(context.getString('what_this_means'), style: AppTypography.companyNameText),
          8.verticalSpace,
          Text(
            explanation,
            style: AppTypography.infoLabel,
          ),
        ],
      ),
    );
  }
}