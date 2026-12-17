import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum TechNotificationIconType {
  route,
  wrench,
  person,
  sync,
  officeAlert,
  officeAlertUrgent,
}

class TechNotificationItemModel {
  final String title;
  final String subtitle;
  final String time;
  final TechNotificationIconType iconType;
  final bool isRead;

  const TechNotificationItemModel({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.iconType,
    this.isRead = false,
  });
}

/// A row inside the notifications card
class TechNotificationItemRow extends StatelessWidget {
  final TechNotificationItemModel item;
  final VoidCallback? onTap;

  const TechNotificationItemRow({
    super.key,
    required this.item,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isUnread = !item.isRead;
    final isUrgent = item.iconType == TechNotificationIconType.officeAlertUrgent;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            /// Square container with icon
            _buildIcon(),
            14.horizontalSpace,

            /// Title + Subtitle details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      if (isUnread) ...[
                        Container(
                          width: 7.w,
                          height: 7.w,
                          margin: EdgeInsets.only(right: 6.w),
                          decoration: BoxDecoration(
                            color: isUrgent
                                ? const Color(0xFFD32F2F)
                                : AppColors.primaryBlue,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 15.sp,
                            fontWeight:
                                isUnread ? FontWeight.w700 : FontWeight.w500,
                            color: isUrgent
                                ? const Color(0xFFD32F2F)
                                : AppColors.darkNavy,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (item.subtitle.trim().isNotEmpty) ...[
                    3.verticalSpace,
                    Text(
                      item.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            8.horizontalSpace,

            /// Time (e.g. 2m, 1h, 3h, Yest.)
            Text(
              item.time,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                fontWeight: isUnread ? FontWeight.w600 : FontWeight.w400,
                color: isUnread ? AppColors.darkNavy : AppColors.textGrey,
              ),
            ),
            8.horizontalSpace,

            /// Trailing chevron
            Icon(
              Icons.chevron_right_rounded,
              size: 20.w,
              color: const Color(0xFF9AA5B5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon() {
    Widget iconWidget;
    Color bgColor = const Color(0xFFE9F1FE);

    switch (item.iconType) {
      case TechNotificationIconType.route:
        iconWidget = SvgPicture.asset(
          AppAssets.icRoute,
          width: 18.w,
          height: 18.w,
          colorFilter: const ColorFilter.mode(
            AppColors.primaryBlue,
            BlendMode.srcIn,
          ),
        );
        break;
      case TechNotificationIconType.wrench:
        iconWidget = SvgPicture.asset(
          AppAssets.icWrench,
          width: 18.w,
          height: 18.w,
          colorFilter: const ColorFilter.mode(
            AppColors.primaryBlue,
            BlendMode.srcIn,
          ),
        );
        break;
      case TechNotificationIconType.person:
        iconWidget = SvgPicture.asset(
          AppAssets.icProfile,
          width: 18.w,
          height: 18.w,
          colorFilter: const ColorFilter.mode(
            AppColors.primaryBlue,
            BlendMode.srcIn,
          ),
        );
        break;
      case TechNotificationIconType.sync:
        iconWidget = SvgPicture.asset(
          AppAssets.icSync,
          width: 18.w,
          height: 18.w,
          colorFilter: const ColorFilter.mode(
            AppColors.primaryBlue,
            BlendMode.srcIn,
          ),
        );
        break;
      case TechNotificationIconType.officeAlert:
        iconWidget = Icon(
          Icons.notifications_active_outlined,
          size: 20.w,
          color: AppColors.primaryBlue,
        );
        break;
      case TechNotificationIconType.officeAlertUrgent:
        bgColor = const Color(0xFFFFE5E5);
        iconWidget = Icon(
          Icons.warning_amber_rounded,
          size: 20.w,
          color: const Color(0xFFD32F2F),
        );
        break;
    }

    return Container(
      width: 40.w,
      height: 40.w,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Center(child: iconWidget),
    );
  }
}
