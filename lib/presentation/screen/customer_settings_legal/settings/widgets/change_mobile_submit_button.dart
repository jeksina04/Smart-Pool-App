import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../util/app_colors.dart';
import '../../../../../../util/app_typography.dart';

class ChangeMobileSubmitButton extends StatelessWidget {
  final int step;
  final bool isLoading;
  final VoidCallback onPressed;

  const ChangeMobileSubmitButton({
    super.key,
    required this.step,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56.h,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
        ),
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const CircularProgressIndicator(color: AppColors.white)
            : Text(
          step == 1 ? 'Send code' : 'Verify & Save',
          style: AppTypography.signInButton,
        ),
      ),
    );
  }
}