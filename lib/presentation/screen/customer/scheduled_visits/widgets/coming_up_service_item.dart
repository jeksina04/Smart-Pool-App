import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../../domain/model/customer_model/scheduled_visits_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import '../../../../service/navigation.dart';

class ComingUpServiceItem extends StatelessWidget {
  final String? visitId;
  final String date;
  final String description;
  final bool canMarkNotAvailable;
  final NotAvailableModel? notAvailable;
  final VoidCallback? onMarkNotAvailable;
  final VoidCallback? onUndo;

  const ComingUpServiceItem({
    super.key,
    this.visitId,
    required this.date,
    required this.description,
    this.canMarkNotAvailable = false,
    this.notAvailable,
    this.onMarkNotAvailable,
    this.onUndo,
  });

  @override
  Widget build(BuildContext context) {
    final bool isUnavailable = notAvailable != null;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: AppColors.infoBannerBg,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: SvgPicture.asset(
                AppAssets.icCalendar,
                colorFilter: const ColorFilter.mode(
                  AppColors.primaryBlue,
                  BlendMode.srcIn,
                ),
              ),
            ),
            title: Text(date, style: AppTypography.sectionHeader),
            subtitle: Text(description, style: AppTypography.infoLabel),
            trailing: SvgPicture.asset(AppAssets.icChevronRight),
            onTap: () {
              Navigator.pushNamed(context, Routes.upcomingVisit, arguments: {
                'visitId': visitId,
              });
            },
          ),

          // Render "Not Available" badge with Undo button following AppTypography design tokens
          if (isUnavailable) ...[
            4.verticalSpace,
            Row(
              children: [
                Flexible(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: AppColors.notificationRed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      context.getString('not_available', {'reason': notAvailable?.label ?? '',},),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.badgeText.copyWith(
                        color: AppColors.notificationRed,
                      ),
                    ),
                  ),
                ),
                if (notAvailable?.canUndo ?? false) ...[
                  12.horizontalSpace,
                  GestureDetector(
                    onTap: onUndo,
                    child: Text(
                      context.getString('undo'),
                      style: AppTypography.badgeText.copyWith(
                        color: AppColors.primaryBlue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ] else if (canMarkNotAvailable) ...[
            // Render "Not available?" action button
            4.verticalSpace,
            GestureDetector(
              onTap: onMarkNotAvailable,
              child: Text(
                "Not available?",
                style: AppTypography.badgeText.copyWith(
                  color: AppColors.primaryBlue,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}