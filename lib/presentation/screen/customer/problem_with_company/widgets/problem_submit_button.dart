import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class ProblemSubmitButton extends StatelessWidget {
  final bool isSubmitting;
  final String? officePhone;
  final VoidCallback onSubmit;

  const ProblemSubmitButton({
    super.key,
    required this.isSubmitting,
    this.officePhone,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 56.h,
          child: ElevatedButton(
            onPressed: isSubmitting ? null : onSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
            ),
            child: isSubmitting
                ? const CircularProgressIndicator(color: AppColors.white)
                : Text(context.getString('send'), style: AppTypography.signInButton),
          ),
        ),
        8.verticalSpace,
        if (officePhone != null && officePhone!.isNotEmpty) ...[
          Center(
            child: Text(
              context.getString('urgent_safety_notice', {'phone': officePhone!}),
              textAlign: TextAlign.center,
              style: AppTypography.dividerText,
            ),
          ),
          8.verticalSpace,
        ],
      ],
    );
  }
}