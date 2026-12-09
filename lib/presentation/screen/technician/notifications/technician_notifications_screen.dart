import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_notifications_interactor.dart';
import 'package:flutter_skeleton/domain/interactor/technician_notifications_read_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_notifications_model.dart';
import 'package:flutter_skeleton/domain/model/technician_today_routes_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import 'widgets/tech_notification_item_row.dart';
import 'widgets/technician_notifications_header_bar.dart';

/// Screen: Technician "Notifications"
class TechnicianNotificationsScreen extends StatefulWidget {
  const TechnicianNotificationsScreen({super.key});

  @override
  State<TechnicianNotificationsScreen> createState() =>
      _TechnicianNotificationsScreenState();
}

class _TechnicianNotificationsScreenState
    extends State<TechnicianNotificationsScreen> {
  List<TechnicianNotificationItem> _items = const [];
  int _unreadCount = 0;
  bool _isLoading = true;
  bool _isMarkingAllRead = false;
  String? _pendingMarkAllReadIdempotencyKey;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications({bool showFullScreenLoader = true}) async {
    if (showFullScreenLoader) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }
    try {
      final res = GetIt.I.isRegistered<GetTechnicianNotifications>()
          ? await GetIt.I.get<GetTechnicianNotifications>()(limit: 50)
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .getNotifications(limit: 50);
      if (!mounted) return;
      final items = res.data?.items ?? const [];
      setState(() {
        _items = items;
        _unreadCount =
            res.data?.unreadCount ?? items.where((i) => !i.read).length;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage =
            e is HttpException ? e.message : 'Unable to load notifications.';
      });
    }
  }

  TechNotificationIconType _iconTypeFor(String type) {
    final normalized = type.trim().toLowerCase();
    if (normalized == 'office_alert_urgent' ||
        (normalized.contains('office_alert') &&
            normalized.contains('urgent'))) {
      return TechNotificationIconType.officeAlertUrgent;
    }
    if (normalized == 'office_alert' || normalized.contains('alert')) {
      return TechNotificationIconType.officeAlert;
    }
    if (normalized.contains('work_order') ||
        normalized.contains('workorder') ||
        normalized == 'wo') {
      return TechNotificationIconType.wrench;
    }
    if (normalized.contains('reassigned') || normalized.contains('assign')) {
      return TechNotificationIconType.person;
    }
    if (normalized.contains('sync')) {
      return TechNotificationIconType.sync;
    }
    return TechNotificationIconType.route;
  }

  String _formatTitle(TechnicianNotificationItem item) {
    final title = item.title.trim();
    if (_iconTypeFor(item.type) == TechNotificationIconType.officeAlertUrgent &&
        title.isNotEmpty &&
        !title.toLowerCase().startsWith('urgent:')) {
      return 'Urgent: $title';
    }
    return title;
  }

  String _formatRelativeTime(String? rawIso) {
    final trimmed = rawIso?.trim() ?? '';
    if (trimmed.isEmpty) return '';
    final parsed = DateTime.tryParse(trimmed)?.toLocal();
    if (parsed == null) return '';

    final now = DateTime.now();
    final diff = now.difference(parsed);
    if (diff.isNegative || diff.inMinutes < 1) {
      return 'now';
    }
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m';
    }

    final today = DateTime(now.year, now.month, now.day);
    final createdDay = DateTime(parsed.year, parsed.month, parsed.day);
    final dayDiff = today.difference(createdDay).inDays;

    if (dayDiff == 0) {
      return '${diff.inHours}h';
    }
    if (dayDiff == 1) {
      return 'Yest.';
    }
    if (dayDiff < 7) {
      return '${dayDiff}d';
    }
    return DateFormat('d MMM').format(parsed);
  }

  ({RouteStopModel? stop, CustomerModel? customer}) _findCachedContext({
    String? targetId,
  }) {
    final id = targetId?.trim() ?? '';
    if (id.isEmpty || !GetIt.I.isRegistered<StorageService>()) {
      return (stop: null, customer: null);
    }
    final data = GetIt.I.get<StorageService>().todayRoutes?.data;
    if (data == null) return (stop: null, customer: null);

    RouteStopModel? matchedStop;
    for (final route in data.routes ?? const <RouteModel>[]) {
      for (final stop in route.stops ?? const <RouteStopModel>[]) {
        if (stop.visitId == id ||
            stop.id == id ||
            stop.poolId == id ||
            stop.workOrder?.id == id) {
          matchedStop = stop;
          break;
        }
      }
      if (matchedStop != null) break;
    }

    CustomerModel? matchedCustomer;
    for (final customer in data.customers ?? const <CustomerModel>[]) {
      if (customer.customerId == id ||
          customer.contractId == (matchedStop?.contractId ?? id) ||
          customer.pool?.id == (matchedStop?.poolId ?? id) ||
          (matchedStop?.customerName != null &&
              customer.name == matchedStop!.customerName)) {
        matchedCustomer = customer;
        break;
      }
    }

    return (stop: matchedStop, customer: matchedCustomer);
  }

  void _onNotificationTap(int index) {
    final item = _items[index];
    if (!item.read) {
      setState(() {
        final updated = List<TechnicianNotificationItem>.from(_items);
        updated[index] = item.copyWith(read: true);
        _items = updated;
        if (_unreadCount > 0) {
          _unreadCount -= 1;
        }
      });
    }

    final screenCode = (item.target?.screen ?? '').trim().toUpperCase();
    final targetId = item.target?.id?.trim();
    final iconType = _iconTypeFor(item.type);

    if (screenCode == 'T4' ||
        screenCode == 'TODAY' ||
        screenCode == 'ROUTE' ||
        (screenCode.isEmpty &&
            (iconType == TechNotificationIconType.route ||
                iconType == TechNotificationIconType.person))) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        Routes.technicianDashboard,
        (route) => false,
        arguments: 0,
      );
      return;
    }

    if (screenCode == 'T6' ||
        screenCode == 'T7' ||
        screenCode == 'STOP' ||
        screenCode == 'STOP_DETAIL') {
      final ctx = _findCachedContext(targetId: targetId);
      final stop = ctx.stop;
      final addr = ctx.customer?.address;
      final customerName = stop?.customerName ?? ctx.customer?.name;
      final poolId = stop?.poolId ?? ctx.customer?.pool?.id;
      final cityStateZip = [
        addr?.city ?? '',
        addr?.state ?? '',
        addr?.zip ?? '',
      ].where((s) => s.trim().isNotEmpty).join(', ');
      final dogStatus = addr?.dogsOnSite == true ? 'Dog on site' : '';
      Navigator.of(context).pushNamed(
        Routes.stopDetail,
        arguments: {
          'visitId': stop?.visitId ?? targetId,
          'poolId': poolId,
          if (customerName != null) 'customerName': customerName,
          if (addr?.fullAddress.isNotEmpty ?? false)
            'address': addr!.fullAddress,
          if (cityStateZip.isNotEmpty) 'cityStateZip': cityStateZip,
          if (addr?.gateCode != null) 'gateCode': addr!.gateCode,
          if (dogStatus.isNotEmpty) 'dogStatus': dogStatus,
          if (addr?.accessNotes != null) 'accessNote': addr!.accessNotes,
          if (screenCode == 'T7') 'initialTab': 1,
        },
      );
      return;
    }

    if (screenCode == 'T8' || screenCode == 'CHECKLIST') {
      final stop = _findCachedContext(targetId: targetId).stop;
      Navigator.of(context).pushNamed(
        Routes.techChecklist,
        arguments: {
          'visitId': stop?.visitId ?? targetId,
          if (stop?.customerName != null) 'customerName': stop!.customerName,
        },
      );
      return;
    }

    if (screenCode == 'T13' || screenCode == 'POOL_HEALTH') {
      final ctx = _findCachedContext(targetId: targetId);
      final stop = ctx.stop;
      final customerName = stop?.customerName ?? ctx.customer?.name;
      final poolId = stop?.poolId ?? ctx.customer?.pool?.id ?? targetId;
      Navigator.of(context).pushNamed(
        Routes.techPoolHealth,
        arguments: {
          'poolId': poolId,
          if (stop?.visitId != null) 'visitId': stop!.visitId,
          if (customerName != null) 'customerName': customerName,
        },
      );
      return;
    }

    if (screenCode == 'T16' || screenCode == 'WORK_ORDERS') {
      Navigator.of(context).pushNamed(Routes.workOrders);
      return;
    }

    if (screenCode == 'T17' ||
        screenCode == 'WORK_ORDER' ||
        screenCode == 'WORK_ORDER_DETAIL' ||
        (screenCode.isEmpty && iconType == TechNotificationIconType.wrench)) {
      final stop = _findCachedContext(targetId: targetId).stop;
      final wo = stop?.workOrder;
      final woNumber = wo?.number != null && wo!.number!.isNotEmpty
          ? (wo.number!.startsWith('WO') ? wo.number! : 'WO #${wo.number}')
          : 'Work Order';
      Navigator.of(context).pushNamed(
        Routes.techWorkOrderDetail,
        arguments: {
          'workOrderId': wo?.id ?? targetId,
          'orderNumber': woNumber,
          if (stop?.customerName != null) 'customer': stop!.customerName,
          if (stop?.jobType?.label != null) 'type': stop!.jobType!.label,
          'scopeOfWork': wo?.title ?? item.body,
        },
      );
      return;
    }

    if (screenCode == 'T23' ||
        screenCode == 'CUSTOMER' ||
        screenCode == 'CUSTOMER_DETAIL') {
      final ctx = _findCachedContext(targetId: targetId);
      final stop = ctx.stop;
      final addr = ctx.customer?.address;
      final customerName = stop?.customerName ?? ctx.customer?.name;
      final poolId = stop?.poolId ?? ctx.customer?.pool?.id;
      final contractId = stop?.contractId ?? ctx.customer?.contractId;
      final customerId = ctx.customer?.customerId ?? targetId;
      Navigator.of(context).pushNamed(
        Routes.techCustomerDetail,
        arguments: {
          if (customerId != null && customerId.isNotEmpty)
            'customerId': customerId,
          if (stop?.visitId != null) 'visitId': stop!.visitId,
          if (poolId != null) 'poolId': poolId,
          if (contractId != null) 'contractId': contractId,
          if (customerName != null) 'name': customerName,
          if (addr?.fullAddress.isNotEmpty ?? false)
            'address': addr!.fullAddress,
        },
      );
      return;
    }

    if (screenCode == 'T25' ||
        screenCode == 'SYNC' ||
        screenCode == 'SYNC_STATUS' ||
        (screenCode.isEmpty && iconType == TechNotificationIconType.sync)) {
      Navigator.of(context).pushNamed(Routes.syncStatus);
      return;
    }

    if (screenCode == 'T30' ||
        screenCode == 'EQUIPMENT' ||
        screenCode == 'EQUIPMENT_DETAIL') {
      Navigator.of(context).pushNamed(
        Routes.techEquipmentDetail,
        arguments: {'equipmentId': targetId},
      );
      return;
    }

    if (screenCode == 'T34' ||
        screenCode == 'BRIEFING' ||
        screenCode == 'STOP_BRIEFING') {
      final ctx = _findCachedContext(targetId: targetId);
      final stop = ctx.stop;
      final addr = ctx.customer?.address;
      final customerName = stop?.customerName ?? ctx.customer?.name;
      Navigator.of(context).pushNamed(
        Routes.techStopBriefing,
        arguments: {
          'visitId': stop?.visitId ?? targetId,
          if (customerName != null) 'customerName': customerName,
          if (addr?.fullAddress.isNotEmpty ?? false)
            'address': addr!.fullAddress,
        },
      );
      return;
    }

    // Fallback for office alerts or screen types without a dedicated destination
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_formatTitle(item)),
        content: Text(item.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  String? _newestCreatedAt() {
    DateTime? newestDt;
    String? newestRaw;
    for (final item in _items) {
      final raw = item.createdAt?.trim();
      if (raw == null || raw.isEmpty) continue;
      final parsed = DateTime.tryParse(raw);
      if (parsed == null) {
        newestRaw ??= raw;
        continue;
      }
      if (newestDt == null || parsed.isAfter(newestDt)) {
        newestDt = parsed;
        newestRaw = raw;
      }
    }
    return newestRaw;
  }

  Future<void> _markAllRead() async {
    if (_isMarkingAllRead) return;

    _pendingMarkAllReadIdempotencyKey ??= ApiService.generateUuidV4();
    setState(() => _isMarkingAllRead = true);

    final through = _newestCreatedAt();
    try {
      final res = GetIt.I.isRegistered<MarkAllTechnicianNotificationsRead>()
          ? await GetIt.I.get<MarkAllTechnicianNotificationsRead>()(
              through: through,
              idempotencyKey: _pendingMarkAllReadIdempotencyKey,
            )
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .markAllNotificationsRead(
                through: through,
                idempotencyKey: _pendingMarkAllReadIdempotencyKey,
              );
      if (!mounted) return;

      _pendingMarkAllReadIdempotencyKey = null;
      final readThroughRaw = res.data?.readThrough?.trim();
      final readThroughDt =
          readThroughRaw != null && readThroughRaw.isNotEmpty
              ? DateTime.tryParse(readThroughRaw)
              : null;

      final updated = _items.map((item) {
        if (readThroughDt == null) {
          return item.copyWith(read: true);
        }
        final itemDt = item.createdAt != null
            ? DateTime.tryParse(item.createdAt!.trim())
            : null;
        if (itemDt == null || !itemDt.isAfter(readThroughDt)) {
          return item.copyWith(read: true);
        }
        return item;
      }).toList();

      setState(() {
        _items = updated;
        _unreadCount = updated.where((i) => !i.read).length;
        _isMarkingAllRead = false;
      });
    } catch (e) {
      if (!mounted) return;
      // Retain _pendingMarkAllReadIdempotencyKey so retrying reuses the same key.
      setState(() => _isMarkingAllRead = false);
      final msg = e is HttpException
          ? e.message
          : 'Unable to mark notifications as read. Tap again to retry.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _items.isEmpty) {
      return const FullScreenLoader();
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pop(_unreadCount);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7FAFC),
        body: SafeArea(
          child: Column(
            children: [
              /// Header bar with circular back button and centered title
              TechnicianNotificationsHeaderBar(
                onBack: () => Navigator.of(context).pop(_unreadCount),
              ),

              /// Scrollable content
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () =>
                      _fetchNotifications(showFullScreenLoader: false),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding:
                        EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                    child: Column(
                      children: [
                        /// Notifications list card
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
                          child: _errorMessage != null && _items.isEmpty
                              ? Padding(
                                  padding: EdgeInsets.all(24.w),
                                  child: Column(
                                    children: [
                                      Text(
                                        _errorMessage!,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: AppTypography.poppinsFont,
                                          fontSize: 13.sp,
                                          color: AppColors.textGrey,
                                        ),
                                      ),
                                      12.verticalSpace,
                                      TextButton(
                                        onPressed: () => _fetchNotifications(),
                                        child: const Text('Retry'),
                                      ),
                                    ],
                                  ),
                                )
                              : _items.isEmpty
                                  ? Padding(
                                      padding: EdgeInsets.all(24.w),
                                      child: Text(
                                        'No notifications yet.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: AppTypography.poppinsFont,
                                          fontSize: 14.sp,
                                          color: AppColors.textGrey,
                                        ),
                                      ),
                                    )
                                  : Column(
                                      children:
                                          List.generate(_items.length, (index) {
                                        final item = _items[index];
                                        final rowModel =
                                            TechNotificationItemModel(
                                          title: _formatTitle(item),
                                          subtitle: item.body,
                                          time: _formatRelativeTime(
                                              item.createdAt),
                                          iconType: _iconTypeFor(item.type),
                                          isRead: item.read,
                                        );
                                        return Column(
                                          children: [
                                            TechNotificationItemRow(
                                              item: rowModel,
                                              onTap: () =>
                                                  _onNotificationTap(index),
                                            ),
                                            if (index != _items.length - 1)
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
                    ),
                  ),
                ),
              ),

              /// Bottom "Mark All Read" action pinned outside of the list
              if (_items.isNotEmpty &&
                  (_unreadCount > 0 ||
                      _items.any((item) => !item.read) ||
                      _isMarkingAllRead))
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),
                  child: TextButton(
                    onPressed: _isMarkingAllRead ? null : _markAllRead,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primaryBlue,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 10.h,
                      ),
                    ),
                    child: _isMarkingAllRead
                        ? SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primaryBlue,
                            ),
                          )
                        : Text(
                            'Mark All Read',
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
