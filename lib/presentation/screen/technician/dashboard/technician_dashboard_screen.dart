import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:flutter_skeleton/domain/interactor/interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_badges_model.dart';
import 'package:flutter_skeleton/domain/model/technician_optimize_route_model.dart';
import 'package:flutter_skeleton/domain/model/technician_today_routes_model.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/bloc/technician_dashboard_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/bloc/technician_dashboard_event.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/bloc/technician_dashboard_state.dart';
import 'package:flutter_skeleton/presentation/screen/technician/menu/technician_menu_screen.dart';
import 'package:flutter_skeleton/presentation/screen/technician/today_route/today_route_screen.dart';
import 'package:flutter_skeleton/presentation/screen/technician/today_route/widgets/optimise_route_bottom_sheet.dart';
import 'package:flutter_skeleton/presentation/screen/technician/today_route/widgets/route_header_bar.dart';
import 'package:flutter_skeleton/presentation/screen/technician/today_route/widgets/route_progress_card.dart';
import 'package:flutter_skeleton/presentation/screen/technician/today_route/widgets/route_stop_item.dart';
import 'package:flutter_skeleton/presentation/screen/technician/today_route/widgets/technician_bottom_nav.dart';
import 'package:flutter_skeleton/presentation/screen/technician/work_orders/widgets/work_order_item_row.dart';
import 'package:flutter_skeleton/presentation/screen/technician/work_orders/widgets/work_orders_header_bar.dart';
import 'package:flutter_skeleton/presentation/screen/technician/work_orders/widgets/work_orders_tab_selector.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/presentation/service/technician_location_tracker.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';

/// Common Dashboard Screen for Technician with unified bottom navigation
/// Tabs:
///  0: Today (Route)
///  1: Map
///  2: Customers
///  3: More (Work Orders)
class TechnicianDashboardScreen extends StatefulWidget {
  final int initialIndex;

  const TechnicianDashboardScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<TechnicianDashboardScreen> createState() => _TechnicianDashboardScreenState();
}

class _TechnicianDashboardScreenState extends State<TechnicianDashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late int _currentIndex;

  // Work Orders tab state (0: Open, 1: Done)
  int _workOrdersTab = 0;

  late final TechnicianDashboardBloc _dashboardBloc;
  TechnicianTodayRoutesData? _routesData;
  TechnicianBadgesData? _badgesData;
  int? _selectedRouteIndex;
  bool _isLoading = false;
  String? _errorMessage;

  // Search filter for Customers tab
  final TextEditingController _customerSearchController = TextEditingController();
  String _customerSearchQuery = '';

  // Fallback stops if API returns empty
  final List<StopItemModel> _fallbackStops = const [
    StopItemModel(
      stopNumber: 1,
      customerName: 'Kaiden Roth',
      address: '14 Oak Lane',
      type: StopType.routine,
      time: '8:00',
      distance: '2.1 mi',
      status: StopStatus.done,
    ),
    StopItemModel(
      stopNumber: 2,
      customerName: 'Alicia Keys',
      address: '26 Marina Way',
      type: StopType.routine,
      time: '9:30',
      distance: '4.4 mi',
      status: StopStatus.next,
    ),
    StopItemModel(
      stopNumber: 3,
      customerName: 'Clay Shannon',
      address: '74 Ridge Rd',
      type: StopType.repair,
      time: '11:00',
      distance: '6.2 mi',
      status: StopStatus.pending,
    ),
    StopItemModel(
      stopNumber: 4,
      customerName: 'Quinn Hull',
      address: '12 Palm Ct',
      type: StopType.serviceCall,
      time: '12:30',
      distance: '3.8 mi',
      status: StopStatus.pending,
    ),
    StopItemModel(
      stopNumber: 5,
      customerName: 'Marta Diaz',
      address: '88 Lakeview Dr',
      type: StopType.routine,
      time: '13:45',
      distance: '5.0 mi',
      status: StopStatus.pending,
    ),
    StopItemModel(
      stopNumber: 6,
      customerName: 'Owen Pike',
      address: '501 Canyon Pines',
      type: StopType.repair,
      time: '15:00',
      distance: '7.4 mi',
      status: StopStatus.pending,
    ),
  ];

  List<StopItemModel> get _stops => _mappedStops;

  // Fallback Work orders data
  final List<WorkOrderItemModel> _fallbackOpenWorkOrders = const [
    WorkOrderItemModel(
      title: 'Filter clean · A. Keys',
      subtitle: 'WO #1042 · due Fri',
      status: WorkOrderStatus.open,
      iconType: WorkOrderIconType.repair,
    ),
    WorkOrderItemModel(
      title: 'Repair callback · Roth',
      subtitle: 'WO #1039 · customer waiting',
      status: WorkOrderStatus.urgent,
      iconType: WorkOrderIconType.warning,
    ),
    WorkOrderItemModel(
      title: 'Pump replace · Hull',
      subtitle: 'WO #1035 · parts ordered',
      status: WorkOrderStatus.approved,
      iconType: WorkOrderIconType.repair,
    ),
  ];

  final List<WorkOrderItemModel> _fallbackDoneWorkOrders = const [
    WorkOrderItemModel(
      title: 'Salt cell service · A. Keys',
      subtitle: 'WO #1031 · completed Fri 1 Aug',
      status: WorkOrderStatus.done,
      iconType: WorkOrderIconType.checkmark,
    ),
    WorkOrderItemModel(
      title: 'Heater ignitor · Pike',
      subtitle: 'WO #1027 · completed Wed 30 Jul',
      status: WorkOrderStatus.done,
      iconType: WorkOrderIconType.checkmark,
    ),
    WorkOrderItemModel(
      title: 'Green pool recovery · Diaz',
      subtitle: 'WO #1022 · completed Mon 28 Jul',
      status: WorkOrderStatus.done,
      iconType: WorkOrderIconType.checkmark,
    ),
    WorkOrderItemModel(
      title: 'Filter deep clean · Shannon',
      subtitle: 'WO #1018 · completed Thu 24 Jul',
      status: WorkOrderStatus.done,
      iconType: WorkOrderIconType.checkmark,
    ),
  ];

  // Customers filter state: 0: All, 1: Active, 2: Inactive
  int _customerStatusFilter = 0;
  bool _filterTagsSelected = false;
  bool _filterOnMyRoute = false;

  // Dynamic customers data from API response with fallback
  List<Map<String, dynamic>> get _customers {
    final apiCustomers = _routesData?.customers;
    if (apiCustomers != null && apiCustomers.isNotEmpty) {
      final routeStops = _todayRoute?.stops ?? [];
      final onRouteContractIds = routeStops
          .map((s) => s.contractId)
          .where((id) => id != null && id.isNotEmpty)
          .toSet();

      return apiCustomers.map((c) {
        final fullAddr = c.address?.fullAddress ?? c.address?.line1 ?? 'Austin, TX';
        final isOnRoute = (c.contractId != null && onRouteContractIds.contains(c.contractId)) ||
            routeStops.any((s) => s.customerName != null && s.customerName == c.name);

        return {
          'name': c.name ?? 'Customer',
          'address': fullAddr,
          'frequency': c.serviceType ?? 'weekly',
          'score': 85,
          'status': 'Active',
          'onRoute': isOnRoute,
          'contractId': c.contractId,
          'customerId': c.customerId,
          'rawCustomer': c,
        };
      }).toList();
    }

    return _fallbackCustomers;
  }

  // Work orders derived from today's route stops with kind == 'work_order'
  List<WorkOrderItemModel> get _openWorkOrders {
    final routeStops = _todayRoute?.stops ?? [];
    final woStops = routeStops.where((s) =>
        s.kind == 'work_order' || (s.workOrder != null && s.status != 'completed' && s.status != 'done')
    ).toList();

    if (woStops.isNotEmpty) {
      return woStops.map((s) {
        final wo = s.workOrder;
        final title = wo?.title ?? '${s.jobType?.label ?? 'Work order'} · ${s.customerName ?? 'Customer'}';
        final woNum = wo?.number != null && wo!.number!.isNotEmpty ? 'WO #${wo.number}' : 'WO';
        return WorkOrderItemModel(
          title: title,
          subtitle: '$woNum · due Today',
          status: WorkOrderStatus.open,
          iconType: WorkOrderIconType.repair,
        );
      }).toList();
    }

    return _fallbackOpenWorkOrders;
  }

  List<WorkOrderItemModel> get _doneWorkOrders {
    final routeStops = _todayRoute?.stops ?? [];
    final doneStops = routeStops.where((s) =>
        (s.kind == 'work_order' || s.workOrder != null) &&
        (s.status == 'completed' || s.status == 'done')
    ).toList();

    if (doneStops.isNotEmpty) {
      return doneStops.map((s) {
        final wo = s.workOrder;
        final title = wo?.title ?? '${s.jobType?.label ?? 'Work order'} · ${s.customerName ?? 'Customer'}';
        final woNum = wo?.number != null && wo!.number!.isNotEmpty ? 'WO #${wo.number}' : 'WO';
        return WorkOrderItemModel(
          title: title,
          subtitle: '$woNum · completed Today',
          status: WorkOrderStatus.done,
          iconType: WorkOrderIconType.checkmark,
        );
      }).toList();
    }

    return _fallbackDoneWorkOrders;
  }

  // Fallback customers data
  final List<Map<String, dynamic>> _fallbackCustomers = const [
    {
      'name': 'Alicia Keys',
      'address': '26 Marina Way',
      'frequency': 'weekly',
      'score': 92,
      'status': 'Active',
      'onRoute': true,
    },
    {
      'name': 'Clay Shannon',
      'address': '19 Juniper Ln',
      'frequency': 'fortnightly',
      'score': 84,
      'status': 'Active',
      'onRoute': true,
    },
    {
      'name': 'Kaiden Roth',
      'address': '88 Oak Ave',
      'frequency': 'weekly',
      'score': 78,
      'status': 'Active',
      'onRoute': true,
    },
    {
      'name': 'Marta Diaz',
      'address': '440 Cedar St',
      'frequency': 'weekly',
      'score': 91,
      'status': 'Active',
      'onRoute': true,
    },
    {
      'name': 'Owen Pike',
      'address': '7 Lake Rd',
      'frequency': 'monthly',
      'score': 61,
      'status': 'Active',
      'onRoute': false,
    },
    {
      'name': 'Quinn Hull',
      'address': '12 Palm Ct',
      'frequency': 'fortnightly',
      'score': 85,
      'status': 'Active',
      'onRoute': true,
    },
    {
      'name': 'Tom Bright',
      'address': '910 Sunset Blvd',
      'frequency': 'weekly',
      'score': 54,
      'status': 'Inactive',
      'onRoute': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _routesData = GetIt.I.get<StorageService>().todayRoutes?.data;
    _dashboardBloc = TechnicianDashboardBloc(GetIt.I.get<Interactor>());
    _dashboardBloc.add(FetchTodayRoutesEvent());
    _dashboardBloc.add(FetchBadgesEvent());
    _syncShiftLocationTracking();
  }

  Future<void> _syncShiftLocationTracking() async {
    try {
      final res = await GetIt.I.get<Interactor>().getTechnicianCurrentShift();
      GetIt.I.get<TechnicianLocationTracker>().syncWithShift(res.data);
    } catch (_) {}
  }

  @override
  void dispose() {
    _dashboardBloc.close();
    _customerSearchController.dispose();
    super.dispose();
  }

  int get _defaultTodayRouteIndex {
    final routes = _routesData?.routes;
    if (routes == null || routes.isEmpty) return 0;
    final nowStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final idx = routes.indexWhere((r) => r.isToday == true || r.date == nowStr);
    return idx >= 0 ? idx : 0;
  }

  RouteModel? get _todayRoute {
    final routes = _routesData?.routes;
    if (routes == null || routes.isEmpty) return null;
    final idx = (_selectedRouteIndex != null &&
            _selectedRouteIndex! >= 0 &&
            _selectedRouteIndex! < routes.length)
        ? _selectedRouteIndex!
        : _defaultTodayRouteIndex;
    return routes[idx];
  }

  String _formatRouteChipLabel(RouteModel route) {
    final now = DateTime.now();
    if (route.date != null && route.date!.isNotEmpty) {
      try {
        final parsed = DateTime.parse(route.date!);
        final isDateToday = parsed.year == now.year &&
            parsed.month == now.month &&
            parsed.day == now.day;
        final formatted = DateFormat('EEE d MMM').format(parsed);
        if (route.isToday == true || isDateToday) {
          return 'Today · $formatted';
        }
        return formatted;
      } catch (_) {
        return route.isToday == true ? 'Today' : (route.date ?? 'Route');
      }
    }
    return route.isToday == true ? 'Today' : 'Route';
  }

  String get _routeTitle {
    final now = DateTime.now();
    final todayFormatted = DateFormat('EEE d MMM').format(now);
    final route = _todayRoute;
    if (route != null && route.date != null && route.date!.isNotEmpty) {
      try {
        final parsed = DateTime.parse(route.date!);
        final isDateToday = parsed.year == now.year &&
            parsed.month == now.month &&
            parsed.day == now.day;
        if (route.isToday == true || isDateToday) {
          return 'Today · $todayFormatted';
        }
        return DateFormat('EEE d MMM').format(parsed);
      } catch (_) {
        return 'Today · $todayFormatted';
      }
    }
    return 'Today · $todayFormatted';
  }

  int get _stopsCompleted {
    final summary = _todayRoute?.summary;
    if (summary?.stopsDone != null) return summary!.stopsDone!;
    final stops = _mappedStops;
    return stops.where((s) => s.status == StopStatus.done).length;
  }

  int get _stopsTotal {
    final summary = _todayRoute?.summary;
    if (summary?.stopsTotal != null && summary!.stopsTotal! > 0) {
      return summary.stopsTotal!;
    }
    return _mappedStops.length;
  }

  String get _totalDistance {
    final summary = _todayRoute?.summary;
    if (summary?.totalMiles != null) {
      return '${summary!.totalMiles} mi';
    }
    return '70.9 mi';
  }

  String get _etaLabel {
    final summary = _todayRoute?.summary;
    if (summary?.endsAtLabel != null && summary!.endsAtLabel!.isNotEmpty) {
      return summary.endsAtLabel!;
    }
    if (summary?.endsAt != null && summary!.endsAt!.isNotEmpty) {
      try {
        final parsed = DateTime.parse(summary.endsAt!).toLocal();
        return DateFormat('h:mm a').format(parsed).toLowerCase();
      } catch (_) {}
    }
    return '4:10 pm';
  }

  List<StopItemModel> get _mappedStops {
    final route = _todayRoute;
    if (route == null || route.stops == null || route.stops!.isEmpty) {
      return _fallbackStops;
    }

    final customers = _routesData?.customers ?? [];
    final nextStopId = route.nextStopId;

    final mappedList = route.stops!.asMap().entries.map((entry) {
      final index = entry.key;
      final stop = entry.value;

      // Match customer
      CustomerModel? customer;
      try {
        customer = customers.firstWhere(
          (c) =>
              (stop.contractId != null && c.contractId == stop.contractId) ||
              (stop.customerName != null && c.name == stop.customerName),
        );
      } catch (_) {
        customer = null;
      }

      final addressText = customer?.address?.fullAddress ??
          customer?.address?.line1 ??
          '14 Oak Lane';

      // Map StopType
      StopType stopType = StopType.routine;
      final jobKey = stop.jobType?.key?.toLowerCase() ?? '';
      if (jobKey.contains('repair')) {
        stopType = StopType.repair;
      } else if (jobKey.contains('service') || jobKey.contains('call')) {
        stopType = StopType.serviceCall;
      }

      // Map StopStatus
      StopStatus status = StopStatus.pending;
      final statusStr = stop.status?.toLowerCase() ?? '';
      final isSkipped = statusStr == 'skipped' ||
          (stop.skipReason != null && stop.skipReason!.isNotEmpty) ||
          stop.customerUnavailable == true;

      if (statusStr == 'done' || statusStr == 'completed') {
        status = StopStatus.done;
      } else if (isSkipped) {
        status = StopStatus.skipped;
      } else if (stop.id == nextStopId || statusStr == 'next') {
        status = StopStatus.next;
      }

      // Format time: null -> leave it out
      String timeDisplay = '';
      if (stop.estimatedArrival != null && stop.estimatedArrival!.isNotEmpty) {
        try {
          final arrival = DateTime.parse(stop.estimatedArrival!).toLocal();
          timeDisplay = DateFormat('h:mm').format(arrival);
        } catch (_) {
          timeDisplay = stop.estimatedArrival!;
        }
      }

      // Format distance: null -> leave it out
      String distDisplay = '';
      if (stop.legMiles != null) {
        distDisplay = '${stop.legMiles} mi';
      }

      final effectiveSkipReason = stop.skipReason ??
          (stop.customerUnavailable == true ? 'Customer unavailable' : null);

      return StopItemModel(
        stopNumber: stop.sequence ?? (index + 1),
        customerName: stop.customerName ?? customer?.name ?? 'Customer',
        address: addressText,
        type: stopType,
        typeLabel: stop.jobType?.label ?? 'Routine',
        jobTypeKey: stop.jobType?.key,
        time: timeDisplay,
        distance: distDisplay,
        status: status,
        skipReason: effectiveSkipReason,
        rawStop: stop,
        customer: customer,
      );
    }).toList();

    // Keep skipped stops at the bottom as required:
    // "a skipped stop has skip_reason, skipped_by and customer_unavailable — show 'Not available: <reason>' and keep it at the bottom"
    final activeList = <StopItemModel>[];
    final skippedList = <StopItemModel>[];

    for (final item in mappedList) {
      if (item.status == StopStatus.skipped ||
          (item.skipReason != null && item.skipReason!.isNotEmpty) ||
          item.rawStop?.customerUnavailable == true) {
        skippedList.add(item);
      } else {
        activeList.add(item);
      }
    }

    return [...activeList, ...skippedList];
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  void _closeDrawer() {
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      _scaffoldKey.currentState?.closeDrawer();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  void _applyOptimisedOrder(
    TechnicianOptimizeRouteData optData,
    TechnicianUpdateRouteOrderData? orderData,
  ) {
    final data = _routesData;
    final currentRoute = _todayRoute;
    if (data == null || data.routes == null || currentRoute == null) {
      _dashboardBloc.add(FetchTodayRoutesEvent());
      return;
    }

    final existingStops = currentRoute.stops ?? [];
    if (existingStops.isEmpty) {
      _dashboardBloc.add(FetchTodayRoutesEvent());
      return;
    }

    final proposedIds = (orderData?.order != null &&
            orderData!.order!.isNotEmpty)
        ? orderData.order!.map((e) => e.stopId).whereType<String>().toList()
        : ((optData.proposedStopIds != null &&
                optData.proposedStopIds!.isNotEmpty)
            ? optData.proposedStopIds!
            : (optData.order
                    ?.map((e) => e.stopId)
                    .whereType<String>()
                    .toList() ??
                []));

    if (proposedIds.isNotEmpty) {
      final stopById = {
        for (final s in existingStops)
          if (s.id != null) s.id!: s,
      };

      final proposedSet = proposedIds.toSet();
      final doneBefore = existingStops.where((s) {
        final st = s.status?.toLowerCase() ?? '';
        return !proposedSet.contains(s.id) &&
            (st == 'done' || st == 'completed');
      }).toList();

      final reorderedProposed = proposedIds
          .map((id) => stopById[id])
          .whereType<RouteStopModel>()
          .toList();

      final remainingStops = existingStops.where((s) {
        final st = s.status?.toLowerCase() ?? '';
        return !proposedSet.contains(s.id) &&
            st != 'done' &&
            st != 'completed';
      }).toList();

      final combined = [...doneBefore, ...reorderedProposed, ...remainingStops];
      final resequenced = combined.asMap().entries.map((entry) {
        final idx = entry.key;
        final s = entry.value;
        return RouteStopModel(
          id: s.id,
          sequence: idx + 1,
          visitId: s.visitId,
          contractId: s.contractId,
          poolId: s.poolId,
          estimatedArrival: s.estimatedArrival,
          estimatedDurationMinutes: s.estimatedDurationMinutes,
          status: s.status,
          skipReason: s.skipReason,
          skippedBy: s.skippedBy,
          customerUnavailable: s.customerUnavailable,
          kind: s.kind,
          workOrder: s.workOrder,
          customerName: s.customerName,
          jobType: s.jobType,
          legMiles: s.legMiles,
        );
      }).toList();

      final firstPending = resequenced.cast<RouteStopModel?>().firstWhere(
            (s) {
              final st = s?.status?.toLowerCase() ?? '';
              return st == 'pending' || st == 'next';
            },
            orElse: () => null,
          );

      final oldSummary = currentRoute.summary;
      final updatedSummary = RouteSummaryModel(
        stopsTotal: oldSummary?.stopsTotal ?? optData.stopsTotal,
        stopsDone: oldSummary?.stopsDone ?? optData.stopsDone,
        totalMiles:
            orderData?.miles ?? optData.optimised?.miles ?? oldSummary?.totalMiles,
        endsAt: orderData?.endsAt ?? optData.optimised?.endsAt ?? oldSummary?.endsAt,
        endsAtLabel: orderData?.endsAtLabel ??
            optData.optimised?.endsAtLabel ??
            oldSummary?.endsAtLabel,
      );

      final updatedRoute = RouteModel(
        id: currentRoute.id,
        date: currentRoute.date,
        status: currentRoute.status,
        publishVersion: currentRoute.publishVersion,
        stops: resequenced,
        isToday: currentRoute.isToday,
        nextStopId: firstPending?.id ?? currentRoute.nextStopId,
        summary: updatedSummary,
      );

      final updatedRoutes = data.routes!.map((r) {
        return r.id == currentRoute.id ? updatedRoute : r;
      }).toList();

      setState(() {
        _routesData = TechnicianTodayRoutesData(
          configVersion: data.configVersion,
          cachedAt: data.cachedAt,
          serviceDays: data.serviceDays,
          routes: updatedRoutes,
          visits: data.visits,
          customers: data.customers,
          previousVisits: data.previousVisits,
          checklists: data.checklists,
          catalogItems: data.catalogItems,
          readingConfig: data.readingConfig,
          dosageRules: data.dosageRules,
          branding: data.branding,
          permissions: data.permissions,
        );
      });
    }

    // Re-pull routes/today to refresh phone's offline copy and leg miles/ETAs
    _dashboardBloc.add(FetchTodayRoutesEvent());

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(orderData?.message ?? 'Route order updated'),
        duration: const Duration(seconds: 2),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return BlocProvider<TechnicianDashboardBloc>.value(
      value: _dashboardBloc,
      child: BlocConsumer<TechnicianDashboardBloc, TechnicianDashboardState>(
        listener: (context, state) {
          if (state is TechnicianDashboardLoadedState) {
            setState(() {
              _routesData = state.routesData;
              _isLoading = false;
              _errorMessage = null;
            });
          } else if (state is TechnicianBadgesLoadedState) {
            setState(() {
              _badgesData = state.badgesData;
            });
          } else if (state is TechnicianDashboardLoadingState) {
            setState(() {
              _isLoading = true;
              _errorMessage = null;
            });
          } else if (state is TechnicianDashboardErrorState) {
            setState(() {
              _isLoading = false;
              _errorMessage = state.message;
            });
          }
        },
        builder: (context, state) {
          if (_routesData == null && state is TechnicianDashboardLoadedState) {
            _routesData = state.routesData;
          }

          final notificationsCount = _badgesData?.notifications ?? 29;
          final workOrdersCount = _badgesData?.workOrders;
          final shoppingListCount = _badgesData?.shoppingList;
          final syncPendingCount = _badgesData?.syncPending;

          return Scaffold(
            key: _scaffoldKey,
      backgroundColor: const Color(0xFFF7FAFC),
      drawerEnableOpenDragGesture: true,
      drawer: Drawer(
        width: 290.w,
        child: TechnicianMenuScreen(
          workOrdersCount: workOrdersCount,
          shoppingListCount: shoppingListCount,
          syncPendingCount: syncPendingCount,
          notificationsCount: notificationsCount,
          onClose: _closeDrawer,
          onNavigateToTab: (index) {
            _closeDrawer();
            _switchTab(index);
          },
          onLogout: () async {
            _closeDrawer();
            GetIt.I.get<TechnicianLocationTracker>().stop();
            await GetIt.I<StorageService>().clear();
            Navigator.of(context).pushNamedAndRemoveUntil(
              Routes.login,
              (route) => false,
            );
          },
        ),
      ),
      bottomNavigationBar: TechnicianBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: [
            _buildTodayRouteTab(),
            _buildMapTab(),
            _buildCustomersTab(),
            _buildMoreWorkOrdersTab(),
          ],
        ),
      ),
    );
        },
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────

  // TAB 0: TODAY ROUTE
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildTodayRouteTab() {
    final stops = _mappedStops;
    final notificationsCount = _badgesData?.notifications ?? 29;
    final routesList = _routesData?.routes ?? [];
    final activeIdx = (_selectedRouteIndex != null &&
            _selectedRouteIndex! >= 0 &&
            _selectedRouteIndex! < routesList.length)
        ? _selectedRouteIndex!
        : _defaultTodayRouteIndex;

    return Column(
      children: [
        RouteHeaderBar(
          title: _routeTitle,
          hasNotification: notificationsCount > 0,
          onMenuTap: _openDrawer,
          onNotificationTap: () {
            Navigator.of(context).pushNamed(Routes.technicianNotifications);
          },
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              _dashboardBloc.add(FetchTodayRoutesEvent());
              _dashboardBloc.add(FetchBadgesEvent());
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(20.w, 6.h, 20.w, 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (routesList.length > 1) ...[
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: List.generate(routesList.length, (i) {
                          final route = routesList[i];
                          final isSelected = i == activeIdx;
                          return Padding(
                            padding: EdgeInsets.only(right: 8.w),
                            child: ChoiceChip(
                              label: Text(_formatRouteChipLabel(route)),
                              selected: isSelected,
                              onSelected: (_) {
                                setState(() {
                                  _selectedRouteIndex = i;
                                });
                              },
                              selectedColor: AppColors.primaryBlue,
                              backgroundColor: AppColors.white,
                              labelStyle: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? AppColors.white
                                    : AppColors.darkNavy,
                              ),
                              side: BorderSide(
                                color: isSelected
                                    ? AppColors.primaryBlue
                                    : const Color(0xFFE2E8F0),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18.r),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    12.verticalSpace,
                  ],
                  RouteProgressCard(
                    completedStops: _stopsCompleted,
                    totalStops: _stopsTotal,
                    distance: _totalDistance,
                    eta: _etaLabel,
                  ),
                  20.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Stops',
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkNavy,
                        ),
                      ),
                      if (_routesData?.permissions?.canOptimise != false)
                        InkWell(
                          onTap: () {
                            OptimiseRouteBottomSheet.show(
                              context,
                              routeId: _todayRoute?.id,
                              onApply: _applyOptimisedOrder,
                            );
                          },
                          borderRadius: BorderRadius.circular(8.r),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6.w,
                              vertical: 4.h,
                            ),
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  AppAssets.icRoute,
                                  width: 16.w,
                                  height: 16.w,
                                  colorFilter: const ColorFilter.mode(
                                    AppColors.primaryBlue,
                                    BlendMode.srcIn,
                                  ),
                                ),
                                6.horizontalSpace,
                                Text(
                                  'Optimise',
                                  style: TextStyle(
                                    fontFamily: AppTypography.poppinsFont,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  12.verticalSpace,
                  if (_isLoading && _routesData == null) ...[
                    Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40.h),
                        child: const CircularProgressIndicator(
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                  ] else ...[
                    Container(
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
                      child: Column(
                        children: List.generate(stops.length, (index) {
                          final stop = stops[index];
                          return Column(
                            children: [
                              RouteStopItem(
                                stop: stop,
                                onTap: () async {
                                  final rawStop = stop.rawStop;
                                  final CustomerModel? customer =
                                      stop.customer is CustomerModel
                                          ? stop.customer as CustomerModel
                                          : null;

                                  // If kind: work_order, open in T17 (TechWorkOrderDetailScreen)
                                  if (rawStop?.kind == 'work_order' ||
                                      rawStop?.workOrder != null) {
                                    final wo = rawStop?.workOrder;
                                    final woNum = wo?.number != null && wo!.number!.isNotEmpty
                                        ? (wo.number!.startsWith('WO') ? wo.number! : 'WO #${wo.number}')
                                        : 'WO #1042';
                                    await Navigator.of(context).pushNamed(
                                      Routes.techWorkOrderDetail,
                                      arguments: {
                                        'workOrderId': wo?.id,
                                        'orderNumber': woNum,
                                        'customer': stop.customerName,
                                        'type': stop.typeLabel,
                                        'scopeOfWork': wo?.title ??
                                            'Strip and deep-clean the cartridge filter, replace both O-rings, pressure test, and log the pressure reading before and after.',
                                        'status': 'Approved',
                                        'dueDate': 'Today',
                                      },
                                    );
                                    // Pull route again after finishing/returning from work order
                                    _dashboardBloc.add(FetchTodayRoutesEvent());
                                    return;
                                  }

                                  // Otherwise standard stop detail
                                  await Navigator.of(context).pushNamed(
                                    Routes.stopDetail,
                                    arguments: {
                                      'customerName': stop.customerName,
                                      'address': stop.address,
                                      'cityStateZip': customer?.address != null
                                          ? '${customer!.address!.city ?? ''}, ${customer.address!.state ?? ''} ${customer.address!.zip ?? ''}'.trim()
                                          : 'Austin, TX 78704',
                                      'gateCode': customer?.address?.gateCode != null &&
                                              customer!.address!.gateCode!.isNotEmpty
                                          ? 'Gate ${customer.address!.gateCode}'
                                          : 'Gate #1324',
                                      'dogStatus': customer?.address?.dogsOnSite == true
                                          ? 'Dog on site'
                                          : 'No dog on site',
                                      'accessNote': customer?.address?.accessNotes ??
                                          'Access: Enter through the left gate.',
                                    },
                                  );
                                  // Pull route again after any route changes
                                  _dashboardBloc.add(FetchTodayRoutesEvent());
                                },
                              ),
                              if (index != stops.length - 1)
                                const Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: Color(0xFFF0F3F6),
                                ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        // Bottom Fixed Container: Tell the office & Start route button
        Container(
          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 12.h),
          decoration: const BoxDecoration(
            color: Color(0xFFF7FAFC),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildRunningLateButton(),
              12.verticalSpace,
              _buildStartRouteButton(stops),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRunningLateButton() {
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
          onTap: () {},
          borderRadius: BorderRadius.circular(26.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.notifications_none_rounded,
                size: 20.w,
                color: AppColors.darkNavy,
              ),
              8.horizontalSpace,
              Text(
                'Tell the office I am running late',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 14.sp,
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

  Widget _buildStartRouteButton(List<StopItemModel> stops) {
    return SizedBox(
      width: double.infinity,
      height: 54.h,
      child: ElevatedButton(
        onPressed: () {
          if (stops.isEmpty) return;
          final nextStop = stops.firstWhere(
            (s) => s.status == StopStatus.next,
            orElse: () => stops.first,
          );
          final CustomerModel? customer =
              nextStop.customer is CustomerModel ? nextStop.customer as CustomerModel : null;
          Navigator.of(context).pushNamed(
            Routes.stopDetail,
            arguments: {
              'customerName': nextStop.customerName,
              'address': nextStop.address,
              'cityStateZip': customer?.address != null
                  ? '${customer!.address!.city ?? ''}, ${customer.address!.state ?? ''} ${customer.address!.zip ?? ''}'.trim()
                  : 'Austin, TX 78704',
              'gateCode': customer?.address?.gateCode != null &&
                      customer!.address!.gateCode!.isNotEmpty
                  ? 'Gate ${customer.address!.gateCode}'
                  : 'Gate #1324',
              'dogStatus': customer?.address?.dogsOnSite == true
                  ? 'Dog on site'
                  : 'No dog on site',
              'accessNote': customer?.address?.accessNotes ??
                  'Access: Enter through the left gate.',
              'initialTab': 0, // Info & Pool screen
            },
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(27.r),
          ),
        ),
        child: Text(
          'Start Route',
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // TAB 1: MAP
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildMapTab() {
    return Column(
      children: [
        RouteHeaderBar(
          title: 'Route Map',
          onMenuTap: _openDrawer,
          onNotificationTap: () {
            Navigator.of(context).pushNamed(Routes.technicianNotifications);
          },
        ),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20.w, 6.h, 20.w, 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Simulated Map Visual Card
                Container(
                  width: double.infinity,
                  height: 220.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3EDF7),
                    borderRadius: BorderRadius.circular(20.r),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0C102A50),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Grid line background
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _MapGridPainter(),
                        ),
                      ),
                      // Stop Pins
                      Align(
                        alignment: const Alignment(-0.6, -0.4),
                        child: _buildMapPin(1, 'Kaiden Roth', isDone: true),
                      ),
                      Align(
                        alignment: const Alignment(-0.1, -0.1),
                        child: _buildMapPin(2, 'Alicia Keys', isCurrent: true),
                      ),
                      Align(
                        alignment: const Alignment(0.5, -0.3),
                        child: _buildMapPin(3, 'Clay Shannon'),
                      ),
                      Align(
                        alignment: const Alignment(0.4, 0.4),
                        child: _buildMapPin(4, 'Quinn Hull'),
                      ),
                      Align(
                        alignment: const Alignment(-0.3, 0.5),
                        child: _buildMapPin(5, 'Marta Diaz'),
                      ),
                      // Recenter button
                      Positioned(
                        right: 14.w,
                        bottom: 14.h,
                        child: Container(
                          width: 38.w,
                          height: 38.w,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x14102A50),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.my_location_rounded,
                            size: 19.w,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                18.verticalSpace,

                // Stops along route heading
                Text(
                  'Stops On Map (${_stops.length})',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkNavy,
                  ),
                ),
                12.verticalSpace,

                // List of stops for quick navigation
                Container(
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
                  child: Column(
                    children: List.generate(_stops.length, (index) {
                      final stop = _stops[index];
                      return Column(
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                            leading: Container(
                              width: 32.w,
                              height: 32.w,
                              decoration: BoxDecoration(
                                color: stop.status == StopStatus.done
                                    ? const Color(0xFFE8F5E9)
                                    : (stop.status == StopStatus.next
                                        ? const Color(0xFFE2EDFE)
                                        : const Color(0xFFF0F3F6)),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${stop.stopNumber}',
                                  style: TextStyle(
                                    fontFamily: AppTypography.poppinsFont,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w700,
                                    color: stop.status == StopStatus.done
                                        ? const Color(0xFF2E7D32)
                                        : (stop.status == StopStatus.next
                                            ? AppColors.primaryBlue
                                            : AppColors.textGrey),
                                  ),
                                ),
                              ),
                            ),
                            title: Text(
                              stop.customerName,
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.darkNavy,
                              ),
                            ),
                            subtitle: Text(
                              '${stop.distance} · ETA ${stop.time}',
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 12.sp,
                                color: AppColors.textGrey,
                              ),
                            ),
                            trailing: Icon(
                              Icons.directions_rounded,
                              color: AppColors.primaryBlue,
                              size: 24.w,
                            ),
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                Routes.techVisitDetail,
                                arguments: {
                                  'visitDate': 'Today',
                                  'technicianName': stop.customerName,
                                },
                              );
                            },
                          ),
                          if (index != _stops.length - 1)
                            const Divider(height: 1, thickness: 1, color: Color(0xFFF0F3F6)),
                        ],
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMapPin(int number, String label, {bool isDone = false, bool isCurrent = false}) {
    final bgColor = isDone
        ? const Color(0xFF2E7D32)
        : (isCurrent ? AppColors.primaryBlue : AppColors.darkNavy);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(6.r),
            boxShadow: const [
              BoxShadow(color: Color(0x1A000000), blurRadius: 4),
            ],
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.darkNavy,
            ),
          ),
        ),
        4.verticalSpace,
        Container(
          width: 26.w,
          height: 26.w,
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.white, width: 2),
            boxShadow: const [
              BoxShadow(color: Color(0x1F000000), blurRadius: 4, offset: Offset(0, 2)),
            ],
          ),
          child: Center(
            child: Text(
              '$number',
              style: TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w800,
                fontSize: 11.sp,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // TAB 2: CUSTOMERS
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildCustomersTab() {
    final filtered = _customers.where((c) {
      // 1. Status segment filter
      if (_customerStatusFilter == 1 && c['status'] != 'Active') return false;
      if (_customerStatusFilter == 2 && c['status'] != 'Inactive') return false;

      // 2. On my route filter
      if (_filterOnMyRoute && (c['onRoute'] != true)) return false;

      // 3. Search query
      if (_customerSearchQuery.isEmpty) return true;
      final q = _customerSearchQuery.toLowerCase();
      final name = (c['name'] as String).toLowerCase();
      final addr = (c['address'] as String).toLowerCase();
      return name.contains(q) || addr.contains(q);
    }).toList();

    return Column(
      children: [
        // Custom Header Bar with Hamburger, Title "Customers (7)", and "+" button
        _buildCustomersHeaderBar(),

        // Fixed Top Controls: Search Bar, Filter Chips, Segmented Filter
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCustomerSearchBar(),
              14.verticalSpace,
              _buildCustomerFilterChips(),
              16.verticalSpace,
              _buildCustomerSegmentedFilter(),
              16.verticalSpace,
            ],
          ),
        ),

        // Scrollable Area (Customer items list)
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
            child: Container(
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
              child: Column(
                children: List.generate(filtered.length, (index) {
                  final item = filtered[index];
                  return Column(
                    children: [
                      _buildCustomerCardRow(item),
                      if (index != filtered.length - 1)
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0xFFF0F3F6),
                        ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ),

        // Info Banner for Inactive customers (fixed at bottom, hidden on Active tab)
        if (_customerStatusFilter != 1)
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 12.h),
            child: _buildInactiveCustomersBanner(),
          ),
      ],
    );
  }

  Widget _buildCustomersHeaderBar() {
    final int count = _customerStatusFilter == 1
        ? _customers.where((c) => c['status'] == 'Active').length
        : _customerStatusFilter == 2
            ? _customers.where((c) => c['status'] == 'Inactive').length
            : _customers.length;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 3-line hamburger menu button
          InkWell(
            onTap: _openDrawer,
            borderRadius: BorderRadius.circular(20.r),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: const BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x0C102A50),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.menu_rounded,
                  size: 22.w,
                  color: AppColors.darkNavy,
                ),
              ),
            ),
          ),

          // Title: Customers (7 / 4 / 1)
          Text(
            'Customers ($count)',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 17.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.darkNavy,
            ),
          ),

          // Right "+" Add button
          InkWell(
            onTap: () {
              Navigator.of(context).pushNamed(Routes.addCustomer);
            },
            borderRadius: BorderRadius.circular(20.r),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: const BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x0C102A50),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.add_rounded,
                  size: 24.w,
                  color: AppColors.darkNavy,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerSearchBar() {
    return Container(
      height: 48.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _customerSearchController,
        onChanged: (val) {
          setState(() => _customerSearchQuery = val);
        },
        decoration: InputDecoration(
          hintText: 'Search by name or address',
          hintStyle: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 14.sp,
            color: const Color(0xFF8A99AD),
          ),
          prefixIcon: Padding(
            padding: EdgeInsets.only(left: 14.w, right: 10.w),
            child: Icon(
              Icons.search_rounded,
              size: 22.w,
              color: const Color(0xFF7A8A9E),
            ),
          ),
          prefixIconConstraints: BoxConstraints(minWidth: 44.w),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
        ),
      ),
    );
  }

  Widget _buildCustomerFilterChips() {
    return Row(
      children: [
        // Tags chip
        InkWell(
          onTap: () {
            setState(() => _filterTagsSelected = !_filterTagsSelected);
          },
          borderRadius: BorderRadius.circular(18.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F1FE),
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_offer_outlined,
                  size: 14.w,
                  color: AppColors.primaryBlue,
                ),
                6.horizontalSpace,
                Text(
                  'Tags',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
        ),
        10.horizontalSpace,

        // On my route chip
        InkWell(
          onTap: () {
            setState(() => _filterOnMyRoute = !_filterOnMyRoute);
          },
          borderRadius: BorderRadius.circular(18.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
            decoration: BoxDecoration(
              color: _filterOnMyRoute ? AppColors.primaryBlue : const Color(0xFFF0F3F7),
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Text(
              'On my route',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: _filterOnMyRoute ? AppColors.white : const Color(0xFF5A6B82),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerSegmentedFilter() {
    return Container(
      width: double.infinity,
      height: 48.h,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06102A50),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildSegmentButton('All', 0),
          _buildSegmentButton('Active', 1),
          _buildSegmentButton('Inactive', 2),
        ],
      ),
    );
  }

  Widget _buildSegmentButton(String title, int index) {
    final isSelected = _customerStatusFilter == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _customerStatusFilter = index);
        },
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(20.r),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 14.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              color: isSelected ? AppColors.white : AppColors.darkNavy,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerCardRow(Map<String, dynamic> item) {
    final int score = (item['score'] as int?) ?? 80;
    final bool isInactive = item['status'] == 'Inactive';

    Color scoreBg;
    Color scoreTextColor;

    if (score >= 80) {
      scoreBg = const Color(0xFFE2F6EC);
      scoreTextColor = const Color(0xFF0F7645);
    } else if (score >= 70) {
      scoreBg = const Color(0xFFFEF3E2);
      scoreTextColor = const Color(0xFFB57008);
    } else {
      scoreBg = const Color(0xFFFFEBEE);
      scoreTextColor = const Color(0xFFD32F2F);
    }

    return InkWell(
      onTap: isInactive
          ? null
          : () {
              Navigator.of(context).pushNamed(
                Routes.techCustomerDetail,
                arguments: {
                  'name': item['name'],
                  'address': item['address'],
                  'frequency': item['frequency'],
                  'healthScore': score,
                  'nextVisit': 'Mon',
                  'workOrdersCount': 1,
                  'shoppingItemsCount': 2,
                },
              );
            },
      borderRadius: BorderRadius.circular(16.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Blue Icon avatar box
            Container(
              width: 44.w,
              height: 44.w,
              decoration: BoxDecoration(
                color: const Color(0xFFEDF4FE),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Center(
                child: SvgPicture.asset(
                  AppAssets.icProfile,
                  width: 22.w,
                  height: 22.w,
                  colorFilter: const ColorFilter.mode(
                    AppColors.primaryBlue,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            12.horizontalSpace,

            // Details (Name, Address · frequency)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['name'] as String,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkNavy,
                    ),
                  ),
                  4.verticalSpace,
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '${item['address']} · ${item['frequency']}',
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textGrey,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isInactive) ...[
                        6.horizontalSpace,
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F3F7),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Text(
                            'Inactive',
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF5A6B82),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            8.horizontalSpace,

            // Score Pill Badge
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: scoreBg,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                '$score',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: scoreTextColor,
                ),
              ),
            ),
            8.horizontalSpace,

            // Trailing Chevron (hidden if inactive)
            if (!isInactive)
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

  Widget _buildInactiveCustomersBanner() {
    final String text = _customerStatusFilter == 2
        ? 'Inactive customers stay on the list so their pool history is never lost.'
        : 'Inactive customers stay on the list. The office keeps them for re-marketing, and you may still be asked to quote one.';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F1FE),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: AppTypography.poppinsFont,
          fontSize: 12.5.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryBlue,
          height: 1.4,
        ),
      ),
    );
  }

  Widget _buildAlphabetIndex() {
    const alphabet = [
      'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J',
      'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T',
      'U', 'V', 'W', 'X', 'Y', 'Z'
    ];

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: alphabet.map((letter) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 0.8.h),
            child: Text(
              letter,
              style: TextStyle(
                fontSize: 9.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryBlue,
                height: 1.0,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // TAB 3: MORE / WORK ORDERS
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildMoreWorkOrdersTab() {
    final activeOrders = _workOrdersTab == 0 ? _openWorkOrders : _doneWorkOrders;

    return Column(
      children: [
        WorkOrdersHeaderBar(
          onMenuTap: _openDrawer,
          onAddTap: () {
            Navigator.of(context).pushNamed(Routes.newWorkOrder);
          },
        ),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
            child: Column(
              children: [
                WorkOrdersTabSelector(
                  selectedIndex: _workOrdersTab,
                  onTabChanged: (index) {
                    setState(() => _workOrdersTab = index);
                  },
                ),
                20.verticalSpace,
                Container(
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
                  child: Column(
                    children: List.generate(activeOrders.length, (index) {
                      final item = activeOrders[index];
                      return Column(
                        children: [
                          WorkOrderItemRow(
                            item: item,
                            onTap: () {
                              _navigateToWorkOrderDetail(item);
                            },
                          ),
                          if (index != activeOrders.length - 1)
                            const Divider(
                              height: 1,
                              thickness: 1,
                              color: Color(0xFFF0F3F6),
                            ),
                        ],
                      );
                    }),
                  ),
                ),
                if (_workOrdersTab == 0) ...[
                  32.verticalSpace,
                  _buildNewWorkOrderButton(),
                ],
              ],
            ),
          ),
        ),
      ],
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
          onTap: () {
            Navigator.of(context).pushNamed(Routes.newWorkOrder);
          },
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

  void _navigateToWorkOrderDetail(WorkOrderItemModel item) {
    if (_workOrdersTab == 1 || item.status == WorkOrderStatus.done) {
      _showCompletedReadOnlySnackBar();
      return;
    }

    if (item.subtitle.contains('WO #1039') || item.title.contains('Roth')) {
      Navigator.of(context).pushNamed(
        Routes.techWorkOrderDetail,
        arguments: {
          'orderNumber': 'WO #1039',
          'customer': 'Kaiden Roth',
          'type': 'Repair callback',
          'priority': 'Urgent',
          'priorityBgColor': const Color(0xFFFFECEB),
          'priorityTextColor': const Color(0xFFD63B30),
          'dueDate': 'Today · Mon 4 Aug',
          'scopeOfWork':
              'Pump seal is weeping after last week’s service. Replace the shaft seal, run the pump 15 minutes and check for leaks.',
          'customerNote':
              '"There’s a puddle under the pump again this morning."',
          'partsCount': 1,
        },
      );
      return;
    }

    if (item.subtitle.contains('WO #1035') || item.title.contains('Hull')) {
      Navigator.of(context).pushNamed(
        Routes.techWorkOrderDetail,
        arguments: {
          'orderNumber': 'WO #1035',
          'customer': 'Quinn Hull',
          'type': 'Pump replace',
          'status': 'Approved',
          'dueDate': 'Thu 7 Aug',
          'scopeOfWork':
              'Disconnect faulty pump motor, mount new variable-speed pump, re-plumb suction/discharge lines, and commission timer cycle.',
          'customerNote':
              '"Motor makes a loud screeching noise when it kicks on."',
          'partsCount': 2,
        },
      );
      return;
    }

    if (item.subtitle.contains('WO #1031')) {
      Navigator.of(context).pushNamed(
        Routes.techWorkOrderDetail,
        arguments: {
          'orderNumber': 'WO #1031',
          'customer': 'Alicia Keys',
          'type': 'Salt cell service',
          'status': 'Completed',
          'dueDate': 'Fri 1 Aug',
          'scopeOfWork':
              'Inspect and acid wash titanium cell plates, check salinity sensor calibration, and clear low salt warning on control panel.',
          'customerNote': '"Check cell light has been flashing for three days."',
          'partsCount': 1,
        },
      );
      return;
    }

    Navigator.of(context).pushNamed(
      Routes.techWorkOrderDetail,
      arguments: {
        'orderNumber': 'WO #1042',
        'customer': 'Alicia Keys',
        'type': 'Filter clean',
        'status': 'Approved',
        'dueDate': 'Fri 8 Aug',
        'scopeOfWork':
            'Strip and deep-clean the cartridge filter, replace both O-rings, pressure test, and log the pressure reading before and after.',
        'customerNote':
            '"Pressure gauge has been reading high since the storm."',
        'partsCount': 2,
      },
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD4E3F3)
      ..strokeWidth = 1;

    // Draw grid roads
    for (double x = 20; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 20; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Draw route path line connecting pins
    final routePaint = Paint()
      ..color = AppColors.primaryBlue.withOpacity(0.6)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.2, size.height * 0.3)
      ..lineTo(size.width * 0.45, size.height * 0.45)
      ..lineTo(size.width * 0.75, size.height * 0.35)
      ..lineTo(size.width * 0.7, size.height * 0.7)
      ..lineTo(size.width * 0.35, size.height * 0.75);

    canvas.drawPath(path, routePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
