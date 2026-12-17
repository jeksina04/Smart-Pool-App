import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class LicenceInfoBanner extends StatelessWidget {
  final String companyName;
  final String? disclaimer;

  const LicenceInfoBanner({
    super.key,
    required this.companyName,
    this.disclaimer,
  });

  @override
  Widget build(BuildContext context) {
    final bannerText = (disclaimer != null && disclaimer!.isNotEmpty)
        ? disclaimer!
        : context.getString('licence_disclaimer_notice', {'company': companyName},
    );

    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 12.w, 10.h),
      decoration: BoxDecoration(
        color: AppColors.infoBannerBg,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 3.h),
            child: SvgPicture.asset(
              AppAssets.icBell,
              height: 12.w,
              colorFilter: const ColorFilter.mode(
                AppColors.infoBannerText,
                BlendMode.srcIn,
              ),
            ),
          ),
          8.horizontalSpace,
          Expanded(
            child: Text(
              bannerText,
              style: AppTypography.stripText,
            ),
          ),
        ],
      ),
    );
  }
}