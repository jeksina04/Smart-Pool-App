import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ez_localization/ez_localization.dart';
import 'package:intl/intl.dart';
import '../../../../../domain/model/customer_model/customer_home_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

/// Card displaying upcoming pool service information for customers.
class UpcomingServiceCard extends StatelessWidget {
  final bool isNewUser;
  final UpcomingVisitModel? upcomingVisit;
  final String? companyName;

  const UpcomingServiceCard({
    super.key,
    required this.isNewUser,
    this.upcomingVisit,
    this.companyName,
  });

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final dt = DateTime.parse(dateStr);
      return DateFormat('d MMM yyyy').format(dt);
    } catch (_) {
      return dateStr;
    }
  }

  String _formatTime(String? timeStr) {
    if (timeStr == null || timeStr.isEmpty) return '';
    try {
      return timeStr.toUpperCase();
    } catch (_) {
      return timeStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasVisit = upcomingVisit != null;
    final formattedDate = _formatDate(upcomingVisit?.scheduledDate);
    final formattedTime = _formatTime(upcomingVisit?.estimatedArrival);

    return Container(
      padding: EdgeInsets.all(isNewUser || !hasVisit ? 16.w : 20.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: isNewUser || !hasVisit
                      ? AppColors.newUserMetricChartPlaceholder
                      : AppColors.infoBannerBg,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: SvgPicture.asset(
                  AppAssets.icCalendar,
                  width: 20.w,
                  colorFilter: ColorFilter.mode(
                    isNewUser || !hasVisit ? AppColors.newUserIcon : AppColors.primaryBlue,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              12.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.getString('upcoming_service'), style: AppTypography.cardTitle),
                    4.verticalSpace,
                    Text(
                      !hasVisit
                          ? context.getString('no_visit_scheduled_yet')
                          : (upcomingVisit?.serviceType == 'routine_weekly'
                          ? 'Pool Cleaning'
                          : upcomingVisit?.serviceType ?? context.getString('service_visit_label')),
                      style: AppTypography.sectionHeader,
                    ),
                    if (isNewUser && companyName != null) ...[
                      4.verticalSpace,
                      Text(
                        context.getString('first_visit_info', {'company': companyName!}),
                        style: AppTypography.infoLabel,
                      ),
                    ],
                  ],
                ),
              ),
              SvgPicture.asset(AppAssets.icChevronRight),
            ],
          ),
          if (hasVisit) ...[
            8.verticalSpace,
            const Divider(color: AppColors.dividerColor),
            8.verticalSpace,
            Row(
              children: [
                Row(
                  children: [
                    SvgPicture.asset(AppAssets.icCalendar, width: 14.w, colorFilter: ColorFilter.mode(AppColors.textGrey, BlendMode.srcIn)),
                    8.horizontalSpace,
                    Text(formattedDate, style: AppTypography.infoLabel),
                  ],
                ),
                16.horizontalSpace,
                if (formattedTime.isNotEmpty) ...[
                  Row(
                    children: [
                      SvgPicture.asset(AppAssets.icNavHistory, width: 14.w),
                      8.horizontalSpace,
                      Text(formattedTime, style: AppTypography.infoLabel),
                    ],
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}