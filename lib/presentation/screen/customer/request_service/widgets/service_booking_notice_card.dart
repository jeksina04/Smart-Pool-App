import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class ServiceBookingNoticeCard extends StatelessWidget {
  final String? noticeText;

  const ServiceBookingNoticeCard({super.key, this.noticeText});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 8.w, 8.h),
      decoration: BoxDecoration(
        color: AppColors.infoBannerBg,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            AppAssets.icBell,
            colorFilter: const ColorFilter.mode(AppColors.infoBannerText, BlendMode.srcIn),
          ),
          8.horizontalSpace,
          Expanded(
            child: Text(
              noticeText ?? context.getString('booking_notice'),
              style: AppTypography.stripText,
            ),
          ),
        ],
      ),
    );
  }
}