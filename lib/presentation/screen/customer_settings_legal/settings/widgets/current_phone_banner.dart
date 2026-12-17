import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../../util/app_assets.dart';
import '../../../../../../util/app_colors.dart';
import '../../../../../../util/app_typography.dart';

class CurrentPhoneBanner extends StatelessWidget {
  final String currentPhone;

  const CurrentPhoneBanner({super.key, required this.currentPhone});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Current mobile', style: AppTypography.inputLabel),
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
                AppAssets.icPhone,
                width: 20.w,
                colorFilter: const ColorFilter.mode(AppColors.textGrey, BlendMode.srcIn),
              ),
              12.horizontalSpace,
              Text(
                currentPhone.isNotEmpty ? currentPhone : '+1 555 0134',
                style: AppTypography.cardTitle.copyWith(color: AppColors.textGrey),
              ),
            ],
          ),
        ),
      ],
    );
  }
}