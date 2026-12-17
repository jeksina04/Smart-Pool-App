import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/model/customer_model/customer_home_model.dart';
import '../../../../util/app_colors.dart';
import '../../../service/navigation.dart';
import '../history/history_page.dart';
import '../notifications/notifications_page.dart';
import '../pool_care_support/pool_care_support_page.dart';
import '../profile/profile_page.dart';
import '../services/services_page.dart';
import 'bloc/customer_home_bloc.dart';
import 'bloc/customer_home_event.dart';
import 'bloc/customer_home_state.dart';
import 'widgets/custom_bottom_nav.dart';
import 'widgets/dashboard_home_tab.dart';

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
  late int _currentIndex;
  bool _showNotifications = false;
  late bool _showSupport;
  late CustomerHomeBloc _homeBloc;

  @override
  void initState() {
    super.initState();
    _currentIndex = (widget.initialIndex >= 0 && widget.initialIndex < 4) ? widget.initialIndex : 0;
    _showSupport = widget.initialShowSupport;
    _homeBloc = GetIt.I.get<CustomerHomeBloc>()..add(FetchCustomerHomeEvent());
  }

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
          if (state is CustomerHomeLoadingState) {
            return Scaffold(
              backgroundColor: AppColors.dashboardBg,
              body: const Center(child: CircularProgressIndicator()),
              bottomNavigationBar: CustomBottomNav(
                currentIndex: _currentIndex,
                onTap: (index) => setState(() {
                  _currentIndex = index;
                  _showNotifications = false;
                  _showSupport = false;
                }),
              ),
            );
          }

          CustomerHomeData? homeData;
          int unreadCount = 0;
          bool canSwitchCompany = false;

          if (state is CustomerHomeLoadedState) {
            homeData = state.response.data;
            unreadCount = state.unreadCount;
            canSwitchCompany = state.canSwitchCompany;
          }

          return Scaffold(
            backgroundColor: AppColors.dashboardBg,
            body: _getTabContent(homeData, unreadCount, canSwitchCompany),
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

  Widget _getTabContent(CustomerHomeData? homeData, int unreadCount, bool canSwitchCompany) {
    switch (_currentIndex) {
      case 0:
        if (_showNotifications) {
          return NotificationsPage(
            onBack: () {
              _homeBloc.add(FetchCustomerHomeEvent());
              setState(() => _showNotifications = false);
            },
            onSupportTap: () => setState(() {
              _currentIndex = 3;
              _showNotifications = false;
              _showSupport = true;
            }),
          );
        }
        return DashboardHomeTab(
          homeData: homeData,
          unreadCount: unreadCount,
          canSwitchCompany: canSwitchCompany,
          onRefresh: () async => _homeBloc.add(FetchCustomerHomeEvent()),
          onNotificationsTap: () => setState(() => _showNotifications = true),
          onNavigateTab: (index) => setState(() => _currentIndex = index),
        );

      case 1:
        return const ServicesPage();

      case 2:
        return const HistoryPage();

      case 3:
        return _showSupport
            ? PoolCareSupportPage(onBack: () => setState(() => _showSupport = false))
            : ProfilePage(
          onSupportTap: () => setState(() => _showSupport = true),
          onNotificationsTap: () => setState(() {
            _currentIndex = 0;
            _showNotifications = true;
          }),
        );

      default:
        return DashboardHomeTab(
          homeData: homeData,
          unreadCount: unreadCount,
          canSwitchCompany: canSwitchCompany,
          onRefresh: () async => _homeBloc.add(FetchCustomerHomeEvent()),
          onNotificationsTap: () => setState(() => _showNotifications = true),
          onNavigateTab: (index) => setState(() => _currentIndex = index),
        );
    }
  }
}