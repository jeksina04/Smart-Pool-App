import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class ServiceTypeDropdownField extends StatelessWidget {
  final String selectedServiceType;
  final VoidCallback onTap;

  const ServiceTypeDropdownField({
    super.key,
    required this.selectedServiceType,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(28.r),
          boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              selectedServiceType,
              style: AppTypography.inputText.copyWith(fontWeight: FontWeight.w600, color: AppColors.darkNavy),
            ),
            Icon(Icons.chevron_right, color: AppColors.textGrey, size: 20.sp),
          ],
        ),
      ),
    );
  }
}