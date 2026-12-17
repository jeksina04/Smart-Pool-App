import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class AutoPayCard extends StatelessWidget {
  final bool isEnabled;
  final bool hasDefaultMethod;
  final ValueChanged<bool> onChanged;

  const AutoPayCard({
    super.key,
    required this.isEnabled,
    required this.hasDefaultMethod,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.getString('auto_pay'),
                    style: AppTypography.companyNameText),
                4.verticalSpace,
                Text(context.getString('auto_pay_desc'),
                    style: AppTypography.cardTitle),
              ],
            ),
          ),
          Switch.adaptive(
            value: isEnabled,
            activeColor: AppColors.white,
            activeTrackColor: AppColors.primaryBlue,
            onChanged: hasDefaultMethod ? onChanged : null,
          ),
        ],
      ),
    );
  }
}