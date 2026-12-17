import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../util/app_colors.dart';
import '../../../../../../util/app_typography.dart';

class ChangeMobileInfoCard extends StatelessWidget {
  final int step;

  const ChangeMobileInfoCard({super.key, required this.step});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Text(
        step == 1
            ? 'We text a 4-digit code to the new number. Your mobile changes only after you enter it.'
            : 'Enter the 4-digit code sent to your new mobile number to complete the update.',
        style: AppTypography.infoLabel,
      ),
    );
  }
}