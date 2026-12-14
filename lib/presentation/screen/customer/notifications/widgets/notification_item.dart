import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class NotificationItemTile extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  const NotificationItemTile({super.key, required this.data, this.onTap, this.onAccept, this.onDecline});

  @override
  Widget build(BuildContext context) {
    final bool isRead = data['isRead'] ?? true;
    final String type = data['type'] ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
        onTap: onTap,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        leading: Container(
          width: 40.w,
          height: 40.w,
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: isRead
                ? AppColors.infoBannerBg
                : AppColors.readNotificationIconBg,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: SvgPicture.asset(
            _getIconPath(type),
            colorFilter: ColorFilter.mode(
              isRead
                  ? AppColors.primaryBlue
                  : AppColors.readNotificationIconColor,
              BlendMode.srcIn,),
          ),
        ),
        title: Text(
          data['title'],
          style: AppTypography.sectionHeader.copyWith(
            fontWeight: isRead ? FontWeight.w500 : null,
          ),
        ),
        subtitle: Text(
          data['subtitle'],
          style: AppTypography.infoLabel,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              data['time'],
              style: AppTypography.dayTitle,
            ),
            8.horizontalSpace,
            isRead
                ? SvgPicture.asset(AppAssets.icChevronRight,)
                : Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryBlue,
                      shape: BoxShape.circle,
                    ),
                  ),
          ],
        ),
      ),

        if (type == 'company_invitation' && !isRead) ...[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onAccept,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                    ),
                    child: Text(
                      context.getString('accept'),
                      style: AppTypography.buttonText
                    ),
                  ),
                ),
                12.horizontalSpace,
                Expanded(
                  child: OutlinedButton(
                    onPressed: onDecline,
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                    ),
                    child: Text(
                      context.getString('not_now'),
                      style: AppTypography.buttonText.copyWith(color: AppColors.darkNavy),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ]);
  }

  String _getIconPath(String? type) {
    switch (type) {
      case 'chlorine_low':
      case 'service_paused':
      case 'alert':
        return AppAssets.icAlert;

      case 'company_invitation':
        return AppAssets.icShoppingBag;

      case 'quote_ready':
      case 'invoice_issued':
      case 'office_message':
      case 'message':
        return AppAssets.icDocument;

      case 'visit_completed':
      case 'technician_checked_in':
      case 'checkin':
        return AppAssets.icCheck;

      case 'payment_received':
      case 'payment':
        return AppAssets.icCreditCard;

      case 'visit_rescheduled':
      case 'calendar':
        return AppAssets.icCalendar;

      default:
        return AppAssets.icBell;
    }
  }
}