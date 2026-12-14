import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/screen/customer/dashboard/widgets/greeting_weather_section.dart';
import 'package:flutter_skeleton/presentation/screen/customer/dashboard/widgets/pool_service_company_card.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/model/customer_model/customer_home_model.dart';
import '../../../../domain/use_case/customer/dashboard/get_customer_companies_use_case.dart';
import '../../../../domain/use_case/customer/dashboard/get_notifications_use_case.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/navigation.dart';
import '../../login/bloc/login_state.dart';
import '../history/history_page.dart';
import '../notifications/notifications_page.dart';
import '../pool_care_support/pool_care_support_page.dart';
import '../profile/profile_page.dart';
import '../services/services_page.dart';
import 'bloc/customer_home_bloc.dart';
import 'bloc/customer_home_event.dart';
import 'widgets/custom_bottom_nav.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/quick_actions_grid.dart';
import 'widgets/upcoming_service_card.dart';
import 'widgets/water_metrics_section.dart';
import 'bloc/customer_home_state.dart';

/// Main Dashboard screen for Customers
class DashboardPage extends StatefulWidget {
  final int initialIndex;
  final bool initialShowSupport;

  const DashboardPage({
    super.key,
    this.initialIndex = 0,
    this.initialShowSupport = false,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  /// Current index for bottom navigation
  late int _currentIndex;

  /// Show Notifications flag to handle sub-navigation within the Home tab
  bool _showNotifications = false;
  late bool _showSupport;
  late CustomerHomeBloc _homeBloc;
  //int _unreadCount = 0;

  /// True only when the customer has more than one linked company
  //bool _canSwitchCompany = false;

  @override
  void initState() {
    super.initState();
    //_currentIndex = widget.initialIndex;
    _currentIndex = (widget.initialIndex >= 0 && widget.initialIndex < 4) ? widget.initialIndex : 0;
    _showSupport = widget.initialShowSupport;
    _homeBloc = GetIt.I.get<CustomerHomeBloc>()..add(FetchCustomerHomeEvent());
    //_fetchUnreadNotifications();
    //_checkCanSwitchCompany();
  }

  /// Fetch unread notifications count
  /*void _fetchUnreadNotifications() async {
    try {
      final result = await GetIt.I
          .get<GetNotificationsUseCase>()(limit: 50);

      if (mounted) {
        setState(() {
          _unreadCount = result.dataOrNull?.data?.unreadCount ?? 0;
        });
      }
    } catch (_) {}
  }

  /// Check whether customer has multiple linked companies
  void _checkCanSwitchCompany() async {
    try {
      final result = await GetIt.I
          .get<GetCustomerCompaniesUseCase>()();

      if (mounted) {
        setState(() {
          _canSwitchCompany = result.dataOrNull?.data?.canSwitchCompany ?? false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _canSwitchCompany = false;
        });
      }
    }
  }*/

  @override
  void dispose() {
    _homeBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _homeBloc,
      child: BlocConsumer<CustomerHomeBloc, CustomerHomeState>(
        /*listener: (context, state) {
          if (state is SuccessState<CustomerHomeResModel>) {
            final data = state.loginResponse.data;

            if (data?.company?.isSuspended ?? false) {
              Navigator.pushReplacementNamed(
                context,
                Routes.servicePaused,
                arguments: {
                  'companyName': data?.company?.name ?? '',
                  'unpaidInvoicesCount':
                  data?.billing?.unpaidInvoicesCount ?? 0,
                  'latestPayLink':
                  data?.billing?.latestPayLink ?? '',
                },
              );
            }
          }
        },
        builder: (context, state) {
          CustomerHomeData? homeData;

          if (state is SuccessState<CustomerHomeResModel>) {
            homeData = state.loginResponse.data;
          }

          return Scaffold(
            backgroundColor: AppColors.dashboardBg,
            body: _getTabContent(_currentIndex, homeData),*/

        listener: (context, state) {
          if (state is CustomerHomeLoadedState) {
            final data = state.response.data;
            if (data?.company?.isSuspended ?? false) {
              Navigator.pushReplacementNamed(
                context,
                Routes.servicePaused,
                arguments: {
                  'companyName': data?.company?.name ?? '',
                  'unpaidInvoicesCount': data?.billing?.unpaidInvoicesCount ?? 0,
                  'latestPayLink': data?.billing?.latestPayLink ?? '',
                },
              );
            }
          }
        },
        builder: (context, state) {
          CustomerHomeData? homeData;
          int unreadCount = 0;
          bool canSwitchCompany = false;

          if (state is CustomerHomeLoadedState) {
            homeData = state.response.data;
            //homeData = state.home.data;
            unreadCount = state.unreadCount;
            canSwitchCompany = state.canSwitchCompany;
          }

          return Scaffold(
            backgroundColor: AppColors.dashboardBg,
            body: _getTabContent(_currentIndex, homeData, unreadCount, canSwitchCompany),

            bottomNavigationBar: CustomBottomNav(
              currentIndex: _currentIndex,
              onTap: (index) => setState(() {
                _currentIndex = index;
                _showNotifications = false;
                _showSupport = false;
              }),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDashboardHome(CustomerHomeData? homeData,
      int unreadCount,
      bool canSwitchCompany,) {
    if (_showNotifications) {
      return NotificationsPage(
        onBack: () {
          //_fetchUnreadNotifications();
          //_checkCanSwitchCompany();
          /*setState(() {
            _showNotifications = false;
          });*/

          _homeBloc.add(FetchCustomerHomeEvent());
          setState(() {
            _showNotifications = false;
          });
        },
        onSupportTap: () => setState(() {
          _currentIndex = 3;
          _showNotifications = false;
          _showSupport = true;
        }),
      );
    }

    //final bool isNewUser = homeData?.healthScore == null;
    final bool isNewUser = homeData?.latestVisit?.completedAt == null &&
        (homeData?.waterTrends == null || homeData!.waterTrends!.isEmpty);
    final bool hideRequestService = homeData?.pools?.isEmpty ?? true;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          _homeBloc.add(FetchCustomerHomeEvent());
          //_fetchUnreadNotifications();
          //_checkCanSwitchCompany();
        },
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
              child: DashboardHeader(
                unreadCount: unreadCount,
                onNotificationsTap: () {
                  setState(() {
                    _showNotifications = true;
                  });
                },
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

                    /// User Greeting and Weather header
                    GreetingAndWeatherSection(
                      isNewUser: isNewUser,
                      firstName:
                      homeData?.customer?.firstName ?? '',
                    ),

                    16.verticalSpace,

                    /// Water quality and pH/Chlorine metrics
                    WaterMetricsSection(
                      isNewUser: isNewUser,
                      waterQualityStatus:
                      homeData?.waterQualityStatus ?? '',
                      completedAt:
                      homeData?.latestVisit?.completedAt,
                      readings:
                      homeData?.latestVisit?.readings ?? [],
                      waterTrends: homeData?.waterTrends,
                    ),

                    16.verticalSpace,

                    /// Quick Actions section title
                    Text(context.getString('quick_actions'),
                      style: AppTypography.quickActionsHeading,),

                    16.verticalSpace,

                    /// Grid of actionable buttons
                    QuickActionsGrid(
                      hideRequestService: hideRequestService,
                      onHistoryTap: () {
                        setState(() {
                          _currentIndex = 2;
                        });
                      },
                    ),

                    16.verticalSpace,

                    /// Upcoming maintenance/service card
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _currentIndex = 1;
                        });
                      },
                      child: UpcomingServiceCard(
                        isNewUser: isNewUser,
                        upcomingVisit: homeData?.upcomingVisit,
                        companyName: homeData?.company?.name,
                      ),
                    ),

                    16.verticalSpace,

                    /// Service company card
                    PoolServiceCompanyCard(
                      companyName: homeData?.company?.name,
                      logoUrl: homeData?.company?.logoUrl,

                      /// Show Switch only when multiple companies exist
                      showSwitch: canSwitchCompany,

                      onTap: () async {
                        final result = await Navigator.pushNamed(
                          context,
                          Routes.serviceCompany);

                        if (result is int && mounted) {
                          setState(() {
                            _currentIndex = result;
                          });
                        }
                      },

                      onSwitchTap: () {
                        Navigator.pushNamed(context, Routes.switchCompany,);
                      },
                    ),

                    16.verticalSpace
                  ],
                ),
              ),
            )
          ],
        )
      ),
    );
  }

  /// Helper to return the correct widget based on selected tab
  Widget _getTabContent(
      int index,
      CustomerHomeData? homeData,
      int unreadCount,
      bool canSwitchCompany,
      ) {
    switch (index) {
      case 0:
        return _buildDashboardHome(homeData,
          unreadCount,
          canSwitchCompany,);

      case 1:
        return const ServicesPage();

      case 2:
        return const HistoryPage();

      case 3:
        return _showSupport
            ? PoolCareSupportPage(
          onBack: () {
            setState(() {
              _showSupport = false;
            });
          },
        )
            : ProfilePage(
          onSupportTap: () {
            setState(() {
              _showSupport = true;
            });
          },
          onNotificationsTap: () {
            setState(() {
              _currentIndex = 0;
              _showNotifications = true;
            });
          },
        );
        default:
          return _buildDashboardHome(homeData,
            unreadCount,
            canSwitchCompany,);
    }
  }
}