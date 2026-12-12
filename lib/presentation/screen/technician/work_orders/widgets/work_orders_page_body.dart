import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_work_orders_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_work_orders_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';

import 'work_order_item_row.dart';
import 'work_orders_header_bar.dart';
import 'work_orders_tab_selector.dart';

/// Shared Open / Done Work Orders body used by both WorkOrdersScreen and Dashboard Tab 3.
class WorkOrdersPageBody extends StatefulWidget {
  final VoidCallback onMenuTap;
  final VoidCallback? onBack;
  final String? customerName;
  final bool isActive;
  final VoidCallback? onWorkOrderUpdated;

  const WorkOrdersPageBody({
    super.key,
    required this.onMenuTap,
    this.onBack,
    this.customerName,
    this.isActive = true,
    this.onWorkOrderUpdated,
  });

  @override
  State<WorkOrdersPageBody> createState() => _WorkOrdersPageBodyState();
}

class _WorkOrdersPageBodyState extends State<WorkOrdersPageBody> {
  int _selectedTab = 0; // 0 for Open, 1 for Done

  final Map<String, bool> _isLoadingByTab = {'open': false, 'done': false};
  final Map<String, bool> _hasLoadedByTab = {'open': false, 'done': false};
  final Map<String, String?> _errorByTab = {'open': null, 'done': null};
  final Map<String, List<WorkOrderItemModel>> _ordersByTab = {
    'open': const [],
    'done': const [],
  };

  List<String> _workTypes = const [];
  bool _canCreate = false;

  String get _activeTabKey => _selectedTab == 0 ? 'open' : 'done';

  @override
  void initState() {
    super.initState();
    if (GetIt.I.isRegistered<StorageService>()) {
      final cachedTypes = GetIt.I.get<StorageService>().workTypes;
      if (cachedTypes.isNotEmpty) {
        _workTypes = cachedTypes;
      }
    }
    if (widget.isActive) {
      _fetchWorkOrders(tab: _activeTabKey);
    }
  }

  @override
  void didUpdateWidget(covariant WorkOrdersPageBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive &&
        !oldWidget.isActive &&
        !(_hasLoadedByTab[_activeTabKey] ?? false)) {
      _fetchWorkOrders(tab: _activeTabKey);
    }
  }

  Future<void> _fetchWorkOrders({
    required String tab,
    bool showFullScreenLoader = true,
  }) async {
    if (_isLoadingByTab[tab] == true) return;
    if (showFullScreenLoader) {
      setState(() {
        _isLoadingByTab[tab] = true;
        _errorByTab[tab] = null;
      });
    }

    try {
      final res = GetIt.I.isRegistered<GetTechnicianWorkOrders>()
          ? await GetIt.I.get<GetTechnicianWorkOrders>()(tab: tab)
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .getWorkOrders(tab: tab);
      if (!mounted) return;

      final data = res.data;
      final items = (data?.workOrders ?? const [])
          .map(WorkOrderItemModel.fromApi)
          .toList();
      final types = data?.workTypes ?? const [];
      if (types.isNotEmpty && GetIt.I.isRegistered<StorageService>()) {
        GetIt.I.get<StorageService>().workTypes = types;
      }

      setState(() {
        _ordersByTab[tab] = items;
        if (types.isNotEmpty) {
          _workTypes = types;
        }
        if (data?.canCreate != null) {
          _canCreate = data!.canCreate!;
        }
        _hasLoadedByTab[tab] = true;
        _isLoadingByTab[tab] = false;
        _errorByTab[tab] = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingByTab[tab] = false;
        _errorByTab[tab] =
            e is HttpException ? e.message : 'Unable to load work orders.';
      });
    }
  }

  bool _matchesCustomerFilter(WorkOrderItemModel item) {
    final filter = widget.customerName?.trim();
    if (filter == null || filter.isEmpty) return true;
    final filterLower = filter.toLowerCase();
    final fullCustomerLower = (item.customerName ?? '').toLowerCase();
    final titleLower = item.title.toLowerCase();
    if (fullCustomerLower.contains(filterLower) ||
        titleLower.contains(filterLower)) {
      return true;
    }
    final parts = filterLower.split(RegExp(r'\s+'));
    return parts.any(
      (part) =>
          part.length > 2 &&
          (fullCustomerLower.contains(part) || titleLower.contains(part)),
    );
  }

  Future<void> _openNewWorkOrder() async {
    final created = await Navigator.of(context).pushNamed(
      Routes.newWorkOrder,
      arguments: {
        'workTypes': _workTypes,
      },
    );
    if (!mounted) return;
    if (created is TechnicianWorkOrderItem) {
      final newItem = WorkOrderItemModel.fromApi(created);
      final currentOpen = _ordersByTab['open'] ?? const <WorkOrderItemModel>[];
      final deduplicated = currentOpen
          .where((existing) =>
              existing.id == null ||
              newItem.id == null ||
              existing.id != newItem.id)
          .toList();
      setState(() {
        _selectedTab = 0;
        _ordersByTab['open'] = [newItem, ...deduplicated];
        _hasLoadedByTab['open'] = true;
        _errorByTab['open'] = null;
      });
      _fetchWorkOrders(tab: 'open', showFullScreenLoader: false);
    } else {
      _fetchWorkOrders(tab: _activeTabKey, showFullScreenLoader: false);
    }
    widget.onWorkOrderUpdated?.call();
  }

  Future<void> _navigateToWorkOrderDetail(WorkOrderItemModel item) async {
    if (_selectedTab == 1 || item.status == WorkOrderStatus.done) {
      _showCompletedReadOnlySnackBar();
      return;
    }

    await Navigator.of(context).pushNamed(
      Routes.techWorkOrderDetail,
      arguments: {
        if (item.id != null) 'workOrderId': item.id,
        'orderNumber': item.number ?? 'Work Order',
        if (item.customerName != null) 'customer': item.customerName,
        'type': item.workType ?? item.rawTitle ?? 'Repair',
        if (item.status == WorkOrderStatus.urgent) ...{
          'priority': item.statusLabel ?? 'Urgent',
          'priorityBgColor': const Color(0xFFFFECEB),
          'priorityTextColor': const Color(0xFFD63B30),
        } else ...{
          'status': item.statusLabel ?? 'Open',
        },
        if (item.formattedDueDate != null) 'dueDate': item.formattedDueDate,
        'scopeOfWork': item.scopeOfWork ?? item.rawTitle ?? item.title,
      },
    );
    if (!mounted) return;
    _fetchWorkOrders(tab: _activeTabKey, showFullScreenLoader: false);
    widget.onWorkOrderUpdated?.call();
  }

  void _showCompletedReadOnlySnackBar() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1E2837),
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        margin: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 16.h),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
        content: Text(
          'Completed work orders are read-only.',
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.white,
          ),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildNewWorkOrderButton() {
    return Container(
      width: double.infinity,
      height: 52.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(26.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _openNewWorkOrder,
          borderRadius: BorderRadius.circular(26.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_rounded,
                size: 20.w,
                color: AppColors.darkNavy,
              ),
              8.horizontalSpace,
              Text(
                'New Work Order',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkNavy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabKey = _activeTabKey;
    final isTabLoading = _isLoadingByTab[tabKey] ?? false;
    final hasLoadedTab = _hasLoadedByTab[tabKey] ?? false;
    final tabError = _errorByTab[tabKey];

    if (isTabLoading && !hasLoadedTab) {
      return const FullScreenLoader();
    }

    final rawOrders = _ordersByTab[tabKey] ?? const [];
    final activeOrders = rawOrders.where(_matchesCustomerFilter).toList();

    return Column(
      children: [
        /// Header bar with back/menu button, title, and + button (when canCreate)
        WorkOrdersHeaderBar(
          onMenuTap: widget.onMenuTap,
          onBack: widget.onBack,
          showAddButton: _canCreate,
          onAddTap: _canCreate ? _openNewWorkOrder : null,
        ),

        /// Scrollable content
        Expanded(
          child: RefreshIndicator(
            onRefresh: () =>
                _fetchWorkOrders(tab: tabKey, showFullScreenLoader: false),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.customerName != null &&
                      widget.customerName!.trim().isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      margin: EdgeInsets.only(bottom: 12.h),
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDF4FE),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        'Filtered for ${widget.customerName}',
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                  ],

                  /// Segmented Tab: Open | Done
                  WorkOrdersTabSelector(
                    selectedIndex: _selectedTab,
                    onTabChanged: (index) {
                      setState(() => _selectedTab = index);
                      final nextTab = index == 0 ? 'open' : 'done';
                      _fetchWorkOrders(
                        tab: nextTab,
                        showFullScreenLoader: !(_hasLoadedByTab[nextTab] ?? false),
                      );
                    },
                  ),
                  12.verticalSpace,

                  /// Static subtitle explaining Work Orders
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: Text(
                      'Work orders are bigger jobs, separate from routine service stops.',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ),
                  14.verticalSpace,

                  /// Card container holding work order rows
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x08102A50),
                          blurRadius: 10,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: tabError != null && !hasLoadedTab
                        ? Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 24.h,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  tabError,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: AppTypography.poppinsFont,
                                    fontSize: 13.sp,
                                    color: AppColors.textGrey,
                                  ),
                                ),
                                12.verticalSpace,
                                TextButton(
                                  onPressed: () =>
                                      _fetchWorkOrders(tab: tabKey),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          )
                        : activeOrders.isEmpty
                            ? Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 24.h,
                                ),
                                child: Center(
                                  child: Text(
                                    'No work orders found.',
                                    style: TextStyle(
                                      fontFamily: AppTypography.poppinsFont,
                                      fontSize: 13.sp,
                                      color: AppColors.textGrey,
                                    ),
                                  ),
                                ),
                              )
                            : Column(
                                children: List.generate(
                                  activeOrders.length,
                                  (index) {
                                    final item = activeOrders[index];
                                    return Column(
                                      children: [
                                        WorkOrderItemRow(
                                          item: item,
                                          onTap: () =>
                                              _navigateToWorkOrderDetail(item),
                                        ),
                                        if (index != activeOrders.length - 1)
                                          const Divider(
                                            height: 1,
                                            thickness: 1,
                                            color: Color(0xFFF0F3F6),
                                          ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                  ),
                  if (_selectedTab == 0 && _canCreate) ...[
                    32.verticalSpace,
                    _buildNewWorkOrderButton(),
                  ],
                  16.verticalSpace,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
