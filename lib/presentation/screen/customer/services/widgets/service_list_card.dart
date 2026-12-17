import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../../../../domain/model/customer_model/scheduled_visits_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import '../../../../service/navigation.dart';

class ServiceListCard extends StatelessWidget {
  final ScheduledVisitModel? nextVisit;
  final String? companyName;

  const ServiceListCard({
    super.key,
    this.nextVisit,
    this.companyName,
  });

  String _formatNextVisit(BuildContext context) {
    if (nextVisit == null || nextVisit?.scheduledDate == null) {
      return context.getString('next_visit', {'date': 'None scheduled'});
    }
    try {
      final dt = DateTime.parse(nextVisit!.scheduledDate!);
      final formattedDate = DateFormat('EEE d MMM').format(dt);
      final arrival = nextVisit?.estimatedArrival;
      final fullText = arrival != null && arrival.isNotEmpty
          ? '$formattedDate, $arrival'
          : formattedDate;
      return context.getString('next_visit', {'date': fullText});
    } catch (_) {
      return context.getString('next_visit', {'date': nextVisit!.scheduledDate!});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildItem(
            context,
            icon: AppAssets.icCalendar,
            title: context.getString('scheduled_visits'),
            subtitle: _formatNextVisit(context),
            onTap: () {
              Navigator.pushNamed(context, Routes.scheduledVisits);
            }
          ),
          _buildItem(context,
            icon: AppAssets.icFlask,
            title: context.getString('water_test_service'),
            onTap: () {
              Navigator.pushNamed(context, Routes.waterTest);
            }
          ),
          _buildItem(context,
            icon: AppAssets.icAlert,
            title: context.getString('report_an_issue'),
            onTap: () {
              Navigator.pushNamed(context, Routes.reportIssue);
            }
          ),
          _buildItem(context,
            icon: AppAssets.icWrench,
            title: context.getString('pool_equipment'),
            onTap: () {
              Navigator.pushNamed(context, Routes.poolEquipment);
            }
          ),
          _buildItem(
            context,
            icon: AppAssets.icShoppingBag,
            title: context.getString('service_company'),
            subtitle: companyName ?? '',
            onTap: () {
              Navigator.pushNamed(context, Routes.serviceCompany);
            },
            isLast: true,
          ),
        ]),
    );
  }

  Widget _buildItem(
      BuildContext context, {
        required String icon,
        required String title,
        String? subtitle,
        final VoidCallback? onTap,
        bool isLast = false,
      }) {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          leading: Container(
            width: 40.w,
            height: 40.w,
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: AppColors.infoBannerBg,
              borderRadius: BorderRadius.circular(12.r)),
            child: SvgPicture.asset(
              icon,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryBlue, BlendMode.srcIn)),
          ),
          title: Text(title, style: AppTypography.sectionHeader),
          subtitle: subtitle != null
              ? Text(subtitle, style: AppTypography.infoLabel)
              : null,
          trailing: SvgPicture.asset(AppAssets.icChevronRight),
          onTap: onTap),
        if (!isLast)
          const Divider(
            height: 1,
            color: AppColors.dividerColor,
          ),
      ]);
  }
}