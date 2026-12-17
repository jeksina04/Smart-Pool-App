import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class SharePermissionCheckbox extends StatelessWidget {
  final String companyName;
  final bool isChecked;
  final ValueChanged<bool> onChanged;

  const SharePermissionCheckbox({
    super.key,
    required this.companyName,
    required this.isChecked,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!isChecked),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 22.w,
            height: 22.w,
            child: Checkbox(
              value: isChecked,
              onChanged: (val) => onChanged(val ?? false),
              activeColor: AppColors.primaryBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.r)),
              side: BorderSide(color: AppColors.timerButtonText, width: 2.w),
            ),
          ),
          8.horizontalSpace,
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 2.h),
              child: Text(
                context.getString('share_report_with_company', {'company': companyName}),
                style: AppTypography.infoLabel,
              ),
            ),
          ),
        ],
      ),
    );
  }
}