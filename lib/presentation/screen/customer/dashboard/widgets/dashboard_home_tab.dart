import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../domain/model/customer_model/customer_home_model.dart';
import '../../../../../util/app_typography.dart';
import '../../../../service/navigation.dart';
import 'dashboard_header.dart';
import 'greeting_weather_section.dart';
import 'water_metrics_section.dart';
import 'quick_actions_grid.dart';
import 'upcoming_service_card.dart';
import 'pool_service_company_card.dart';

class DashboardHomeTab extends StatelessWidget {
  final CustomerHomeData? homeData;
  final int unreadCount;
  final bool canSwitchCompany;
  final Future<void> Function() onRefresh;
  final VoidCallback onNotificationsTap;
  final ValueChanged<int> onNavigateTab;

  const DashboardHomeTab({
    super.key,
    required this.homeData,
    required this.unreadCount,
    required this.canSwitchCompany,
    required this.onRefresh,
    required this.onNotificationsTap,
    required this.onNavigateTab,
  });

  @override
  Widget build(BuildContext context) {
    final bool isNewUser = homeData?.latestVisit?.completedAt == null &&
        (homeData?.waterTrends == null || homeData!.waterTrends!.isEmpty);
    final bool hideRequestService = homeData?.pools?.isEmpty ?? true;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: onRefresh,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
              child: DashboardHeader(
                unreadCount: unreadCount,
                onNotificationsTap: onNotificationsTap,
              ),
            ),
            8.verticalSpace,
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    10.verticalSpace,
                    GreetingAndWeatherSection(
                      isNewUser: isNewUser,
                      firstName: homeData?.customer?.firstName ?? '',
                    ),
                    16.verticalSpace,
                    WaterMetricsSection(
                      isNewUser: isNewUser,
                      waterQualityStatus: homeData?.waterQualityStatus ?? '',
                      completedAt: homeData?.latestVisit?.completedAt,
                      readings: homeData?.latestVisit?.readings ?? [],
                      waterTrends: homeData?.waterTrends,
                    ),
                    16.verticalSpace,
                    Text(context.getString('quick_actions'), style: AppTypography.quickActionsHeading),
                    16.verticalSpace,
                    QuickActionsGrid(
                      hideRequestService: hideRequestService,
                      onHistoryTap: () => onNavigateTab(2),
                    ),
                    16.verticalSpace,
                    GestureDetector(
                      onTap: () => onNavigateTab(1),
                      child: UpcomingServiceCard(
                        isNewUser: isNewUser,
                        upcomingVisit: homeData?.upcomingVisit,
                        companyName: homeData?.company?.name,
                      ),
                    ),
                    16.verticalSpace,
                    PoolServiceCompanyCard(
                      companyName: homeData?.company?.name,
                      logoUrl: homeData?.company?.logoUrl,
                      showSwitch: canSwitchCompany,
                      onTap: () async {
                        final result = await Navigator.pushNamed(context, Routes.serviceCompany);
                        if (result is int) onNavigateTab(result);
                      },
                      onSwitchTap: () => Navigator.pushNamed(context, Routes.switchCompany),
                    ),
                    16.verticalSpace,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}