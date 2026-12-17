import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class CurrentEmailBanner extends StatelessWidget {
  final String currentEmail;

  const CurrentEmailBanner({super.key, required this.currentEmail});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Current email', style: AppTypography.inputLabel),
        8.verticalSpace,
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColors.white.withOpacity(0.6),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            children: [
              SvgPicture.asset(
                AppAssets.icSend,
                width: 20.w,
                colorFilter: const ColorFilter.mode(AppColors.textGrey, BlendMode.srcIn),
              ),
              12.horizontalSpace,
              Text(
                currentEmail.isNotEmpty ? currentEmail : 'renee@example.com',
                style: AppTypography.cardTitle.copyWith(color: AppColors.textGrey),
              ),
            ],
          ),
        ),
      ],
    );
  }
}