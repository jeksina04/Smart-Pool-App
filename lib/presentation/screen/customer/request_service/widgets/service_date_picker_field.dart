import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class ServiceDatePickerField extends StatelessWidget {
  final String displayText;
  final bool isSelected;
  final VoidCallback onTap;

  const ServiceDatePickerField({
    super.key,
    required this.displayText,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(28.r),
          boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_outlined, color: AppColors.textGrey, size: 18.sp),
            12.horizontalSpace,
            Text(
              displayText,
              style: isSelected
                  ? AppTypography.inputText.copyWith(fontWeight: FontWeight.w600)
                  : AppTypography.inputHint.copyWith(color: AppColors.darkNavy),
            ),
          ],
        ),
      ),
    );
  }
}