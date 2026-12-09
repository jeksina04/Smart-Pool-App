import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_customer_visits_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_customer_visits_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import 'widgets/service_history_header_bar.dart';
import 'widgets/service_history_item_row.dart';
import 'widgets/service_history_tab_selector.dart';

/// Screen: "T20 · Service history" for a customer
/// Loads GET /api/mob/technician/customers/{id}/visits?range=last4 on open
/// and ?range=all&limit=20 (plus &before=nextBefore for pagination) on All time.
class ServiceHistoryScreen extends StatefulWidget {
  final String? customerId;
  final String customerName;
  final String? poolId;
  final String? contractId;
  final int initialTab;

  const ServiceHistoryScreen({
    super.key,
    this.customerId,
    this.customerName = 'A. Keys',
    this.poolId,
    this.contractId,
    this.initialTab = 0,
  });

  @override
  State<ServiceHistoryScreen> createState() => _ServiceHistoryScreenState();
}

class _ServiceHistoryScreenState extends State<ServiceHistoryScreen> {
  static const int _allTimePageSize = 20;

  late int _selectedTab; // 0 for Last 4, 1 for All time
  String? _customerId;
  String? _apiCustomerName;

  bool _isLoadingLast4 = false;
  bool _hasLoadedLast4 = false;
  String? _last4Error;
  List<TechnicianCustomerVisitHistoryItem> _last4Visits = const [];

  bool _isLoadingAllTime = false;
  bool _isLoadingMoreAllTime = false;
  bool _hasLoadedAllTime = false;
  String? _allTimeError;
  List<TechnicianCustomerVisitHistoryItem> _allTimeVisits = const [];
  String? _allTimeNextBefore;
  int _last4ReqSeq = 0;
  int _allTimeReqSeq = 0;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
    _customerId = _resolveCustomerId();
    if (_customerId != null && _customerId!.isNotEmpty) {
      if (_selectedTab == 0) {
        _fetchLast4(showFullLoader: true);
      } else {
        _fetchAllTime(showFullLoader: true);
      }
    }
  }

  String? _resolveCustomerId() {
    final direct = widget.customerId?.trim();
    if (direct != null && direct.isNotEmpty) return direct;

    try {
      final customers =
          GetIt.I.get<StorageService>().todayRoutes?.data?.customers ?? const [];
      if (customers.isEmpty) return null;

      final contract = widget.contractId?.trim();
      if (contract != null && contract.isNotEmpty) {
        for (final c in customers) {
          if (c.contractId?.trim() == contract &&
              (c.customerId?.trim().isNotEmpty ?? false)) {
            return c.customerId!.trim();
          }
        }
      }

      final pool = widget.poolId?.trim();
      if (pool != null && pool.isNotEmpty) {
        for (final c in customers) {
          if (c.pool?.id?.trim() == pool &&
              (c.customerId?.trim().isNotEmpty ?? false)) {
            return c.customerId!.trim();
          }
        }
      }

      final nameLower = widget.customerName.trim().toLowerCase();
      if (nameLower.isNotEmpty) {
        for (final c in customers) {
          if (c.name?.trim().toLowerCase() == nameLower &&
              (c.customerId?.trim().isNotEmpty ?? false)) {
            return c.customerId!.trim();
          }
        }
      }

      for (final c in customers) {
        if (c.customerId?.trim().isNotEmpty ?? false) {
          return c.customerId!.trim();
        }
      }
    } catch (_) {}
    return null;
  }

  Future<TechnicianCustomerVisitsResModel> _callGetCustomerVisits({
    required String customerId,
    required String range,
    int? limit,
    String? before,
  }) {
    if (GetIt.I.isRegistered<GetTechnicianCustomerVisits>()) {
      return GetIt.I.get<GetTechnicianCustomerVisits>()(
        customerId: customerId,
        range: range,
        limit: limit,
        before: before,
      );
    }
    return TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
        .getCustomerVisits(
      customerId: customerId,
      range: range,
      limit: limit,
      before: before,
    );
  }

  Future<void> _fetchLast4({bool showFullLoader = false}) async {
    final id = _customerId;
    if (id == null || id.isEmpty) return;

    final reqSeq = ++_last4ReqSeq;
    if (showFullLoader || !_hasLoadedLast4) {
      setState(() {
        _isLoadingLast4 = true;
        _last4Error = null;
      });
    }

    try {
      final res = await _callGetCustomerVisits(
        customerId: id,
        range: 'last4',
      );
      if (!mounted || reqSeq != _last4ReqSeq) return;
      final data = res.data;
      setState(() {
        _last4Visits = data?.visits ?? const [];
        if (data?.customerName != null &&
            data!.customerName!.trim().isNotEmpty) {
          _apiCustomerName = data.customerName!.trim();
        }
        _hasLoadedLast4 = true;
        _isLoadingLast4 = false;
        _last4Error = null;
      });
    } catch (e) {
      if (!mounted || reqSeq != _last4ReqSeq) return;
      final message = _extractErrorMessage(e);
      setState(() {
        _isLoadingLast4 = false;
        if (!_hasLoadedLast4) {
          _last4Error = message;
        }
      });
      if (_hasLoadedLast4) {
        _showSnackBar(message);
      }
    }
  }

  Future<void> _fetchAllTime({
    bool showFullLoader = false,
    bool loadMore = false,
  }) async {
    final id = _customerId;
    if (id == null || id.isEmpty) return;
    if (loadMore && (_isLoadingMoreAllTime || _allTimeNextBefore == null)) {
      return;
    }

    final reqSeq = ++_allTimeReqSeq;
    if (loadMore) {
      setState(() => _isLoadingMoreAllTime = true);
    } else if (showFullLoader || !_hasLoadedAllTime) {
      setState(() {
        _isLoadingAllTime = true;
        _allTimeError = null;
      });
    }

    try {
      final res = await _callGetCustomerVisits(
        customerId: id,
        range: 'all',
        limit: _allTimePageSize,
        before: loadMore ? _allTimeNextBefore : null,
      );
      if (!mounted || reqSeq != _allTimeReqSeq) return;
      final data = res.data;
      final incoming = data?.visits ?? const <TechnicianCustomerVisitHistoryItem>[];
      setState(() {
        if (loadMore) {
          final seenIds = _allTimeVisits
              .map((v) => v.visitId)
              .whereType<String>()
              .toSet();
          final fresh = incoming.where(
            (v) => v.visitId == null || !seenIds.contains(v.visitId),
          );
          _allTimeVisits = [..._allTimeVisits, ...fresh];
        } else {
          _allTimeVisits = incoming;
        }
        _allTimeNextBefore = data?.nextBefore;
        if (data?.customerName != null &&
            data!.customerName!.trim().isNotEmpty) {
          _apiCustomerName = data.customerName!.trim();
        }
        _hasLoadedAllTime = true;
        _isLoadingAllTime = false;
        _isLoadingMoreAllTime = false;
        _allTimeError = null;
      });
    } catch (e) {
      if (!mounted || reqSeq != _allTimeReqSeq) return;
      final message = _extractErrorMessage(e);
      setState(() {
        _isLoadingAllTime = false;
        _isLoadingMoreAllTime = false;
        if (!loadMore && !_hasLoadedAllTime) {
          _allTimeError = message;
        }
      });
      if (_hasLoadedAllTime || loadMore) {
        _showSnackBar(message);
      }
    }
  }

  String _extractErrorMessage(Object error) {
    if (error is ApiException) return error.message;
    if (error is HttpException) return error.message;
    if (error is SocketException) return 'Internet not connected';
    return 'Unable to load service history.';
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  String _formatShortCustomerName(String? rawName) {
    final trimmed = rawName?.trim() ?? '';
    if (trimmed.isEmpty) return '';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length < 2) return trimmed;
    final first = parts.first;
    final last = parts.sublist(1).join(' ');
    if (first.endsWith('.') && first.length <= 2) return trimmed;
    return '${first[0].toUpperCase()}. $last';
  }

  String _formatVisitDate(String? rawDate) {
    final trimmed = rawDate?.trim() ?? '';
    if (trimmed.isEmpty) return '—';
    try {
      final parsed = DateTime.parse(trimmed).toLocal();
      return DateFormat('d MMM').format(parsed);
    } catch (_) {
      return trimmed;
    }
  }

  String _formatMonthHeader(String? rawDate) {
    final trimmed = rawDate?.trim() ?? '';
    if (trimmed.isEmpty) return 'Visits';
    try {
      final parsed = DateTime.parse(trimmed).toLocal();
      return DateFormat('MMMM yyyy').format(parsed);
    } catch (_) {
      return 'Visits';
    }
  }

  String _formatNum(num value) {
    final d = value.toDouble();
    if ((d - d.roundToDouble()).abs() < 0.0001) {
      return d.toStringAsFixed(1);
    }
    return double.parse(d.toStringAsFixed(2)).toString();
  }

  ServiceHistoryItemModel _toRowModel(TechnicianCustomerVisitHistoryItem item) {
    final dateStr = _formatVisitDate(item.date);
    final tech = item.technicianName?.trim() ?? '';
    final title = tech.isNotEmpty ? '$dateStr · $tech' : dateStr;

    final detailParts = <String>[];
    if (item.tasksDone != null && item.tasksTotal != null) {
      detailParts.add('${item.tasksDone}/${item.tasksTotal} tasks');
    }
    if (item.freeChlorine != null) {
      detailParts.add('FC ${_formatNum(item.freeChlorine!)}');
    }
    if (item.ph != null) {
      detailParts.add('pH ${_formatNum(item.ph!)}');
    }

    return ServiceHistoryItemModel(
      dateAndTechnician: title,
      details: detailParts.join(' · '),
    );
  }

  void _onTabChanged(int index) {
    if (_selectedTab == index) return;
    setState(() => _selectedTab = index);
    if (_customerId == null || _customerId!.isEmpty) return;
    if (index == 0 && !_hasLoadedLast4) {
      _fetchLast4(showFullLoader: true);
    } else if (index == 1 && !_hasLoadedAllTime) {
      _fetchAllTime(showFullLoader: true);
    }
  }

  Future<void> _onRefresh() async {
    if (_selectedTab == 0) {
      await _fetchLast4();
    } else {
      await _fetchAllTime();
    }
  }

  @override
  Widget build(BuildContext context) {
    final shortName = _formatShortCustomerName(
      _apiCustomerName ?? widget.customerName,
    );
    final headerTitle =
        shortName.isNotEmpty ? 'History · $shortName' : 'Service history';

    final isInitialLoading = (_selectedTab == 0 && _isLoadingLast4 && !_hasLoadedLast4) ||
        (_selectedTab == 1 && _isLoadingAllTime && !_hasLoadedAllTime);
    final activeError = _selectedTab == 0 ? _last4Error : _allTimeError;
    final hasLoadedActive = _selectedTab == 0 ? _hasLoadedLast4 : _hasLoadedAllTime;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            ServiceHistoryHeaderBar(
              title: headerTitle,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
              child: ServiceHistoryTabSelector(
                selectedIndex: _selectedTab,
                onTabChanged: _onTabChanged,
              ),
            ),
            12.verticalSpace,
            Expanded(
              child: (_customerId == null || _customerId!.isEmpty)
                  ? _buildEmptyState('Select a customer to view service history.')
                  : isInitialLoading
                      ? const FullScreenLoader()
                      : (activeError != null && !hasLoadedActive)
                          ? _buildErrorState(activeError)
                          : _buildHistoryContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 14.sp,
                color: const Color(0xFF64748B),
              ),
            ),
            16.verticalSpace,
            ElevatedButton(
              onPressed: () {
                if (_selectedTab == 0) {
                  _fetchLast4(showFullLoader: true);
                } else {
                  _fetchAllTime(showFullLoader: true);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24.r),
                ),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 32.h),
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
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 14.sp,
                color: AppColors.textGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryContent() {
    if (_selectedTab == 0) {
      if (_last4Visits.isEmpty) {
        return _buildEmptyState('No past visits yet.');
      }
      return RefreshIndicator(
        onRefresh: _onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
          children: [
            _buildItemsCard(_last4Visits),
            24.verticalSpace,
          ],
        ),
      );
    }

    if (_allTimeVisits.isEmpty) {
      return _buildEmptyState('No past visits yet.');
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - 160 &&
            _allTimeNextBefore != null &&
            !_isLoadingMoreAllTime) {
          _fetchAllTime(loadMore: true);
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: _onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
          children: [
            ..._buildAllTimeSections(),
            if (_allTimeNextBefore != null) ...[
              16.verticalSpace,
              _buildLoadMoreButton(),
            ],
            24.verticalSpace,
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAllTimeSections() {
    final grouped = <String, List<TechnicianCustomerVisitHistoryItem>>{};
    for (final visit in _allTimeVisits) {
      final month = _formatMonthHeader(visit.date);
      grouped
          .putIfAbsent(month, () => <TechnicianCustomerVisitHistoryItem>[])
          .add(visit);
    }

    final widgets = <Widget>[];
    final entries = grouped.entries.toList();
    for (int i = 0; i < entries.length; i++) {
      final entry = entries[i];
      widgets.add(
        Padding(
          padding: EdgeInsets.only(bottom: 12.h, top: i == 0 ? 0 : 20.h),
          child: Text(
            entry.key,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.darkNavy,
            ),
          ),
        ),
      );
      widgets.add(_buildItemsCard(entry.value));
    }
    return widgets;
  }

  Widget _buildItemsCard(List<TechnicianCustomerVisitHistoryItem> visits) {
    return Container(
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
        children: List.generate(visits.length, (index) {
          final visit = visits[index];
          return Column(
            children: [
              ServiceHistoryItemRow(
                item: _toRowModel(visit),
                onTap: () {
                  Navigator.of(context).pushNamed(
                    Routes.techVisitDetail,
                    arguments: {
                      if (visit.visitId != null) 'visitId': visit.visitId,
                      'visitDate': _formatVisitDate(visit.date),
                      'technicianName':
                          (visit.technicianName?.trim().isNotEmpty ?? false)
                              ? visit.technicianName!.trim()
                              : 'Technician',
                    },
                  );
                },
              ),
              if (index != visits.length - 1)
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFF0F3F6),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildLoadMoreButton() {
    return SizedBox(
      width: double.infinity,
      height: 48.h,
      child: OutlinedButton(
        onPressed: _isLoadingMoreAllTime
            ? null
            : () => _fetchAllTime(loadMore: true),
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.primaryBlue,
          side: const BorderSide(color: Color(0xFFD6E4FA)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
          ),
        ),
        child: _isLoadingMoreAllTime
            ? SizedBox(
                width: 18.w,
                height: 18.w,
                child: const CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(
                'Load more',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}
