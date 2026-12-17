import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/interactor.dart';
import 'package:flutter_skeleton/domain/interactor/technician_pool_equipment_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_pool_equipment_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_detail_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/location.dart';
import 'package:flutter_skeleton/presentation/service/misc.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'widgets/equipment_formatters.dart';
import 'widgets/stop_detail_options_bottom_sheet.dart';

/// Screen: "T6 · Stop detail — Info / Pool"
/// Loads visit details via GET /api/mob/technician/visits/{id} (keeping ETag header),
/// pool & equipment passport via GET /api/mob/technician/pools/{id}/equipment,
/// and triggers POST /api/mob/technician/visits/{id}/on-my-way on Navigate.
class StopDetailInfoScreen extends StatefulWidget {
  final String? visitId;
  final String? poolId;
  final String customerName;
  final String address;
  final String cityStateZip;
  final String gateCode;
  final String dogStatus;
  final String accessNote;
  final int? healthScore;
  final int itemsNeededCount;
  final int workOrdersCount;
  final int initialTab;

  const StopDetailInfoScreen({
    super.key,
    this.visitId,
    this.poolId,
    this.customerName = 'Alicia Keys',
    this.address = '26 Marina Way',
    this.cityStateZip = '',
    this.gateCode = '',
    this.dogStatus = '',
    this.accessNote = '',
    this.healthScore,
    this.itemsNeededCount = 0,
    this.workOrdersCount = 0,
    this.initialTab = 0,
  });

  @override
  State<StopDetailInfoScreen> createState() => _StopDetailInfoScreenState();
}

class _StopDetailInfoScreenState extends State<StopDetailInfoScreen> {
  late int _selectedTab; // 0 for Info, 1 for Pool
  String? _visitId;
  String? _poolId;
  TechnicianVisitDetailData? _visitDetail;
  TechnicianPoolEquipmentData? _poolEquipmentData;
  String? _etag;
  bool _isLoading = false;
  bool _isLoadingPool = false;
  bool _isSendingOnMyWay = false;
  String? _pendingOnMyWayIdempotencyKey;
  String? _errorMessage;
  String? _poolError;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
    _visitId = _resolveVisitId();
    _poolId = _resolvePoolId();
    if (_visitId != null && _visitId!.isNotEmpty) {
      _etag = GetIt.I.get<StorageService>().getVisitEtag(_visitId!);
      _fetchVisitDetail();
    }
    if (_selectedTab == 1 && _poolId != null && _poolId!.isNotEmpty) {
      _fetchPoolEquipment();
    }
  }

  String? _resolveVisitId() {
    if (widget.visitId != null && widget.visitId!.trim().isNotEmpty) {
      return widget.visitId!.trim();
    }
    try {
      final routesData = GetIt.I.get<StorageService>().todayRoutes?.data;
      return routesData?.resolveLinkIds(customerName: widget.customerName).visitId;
    } catch (_) {}
    return null;
  }

  String? _resolvePoolId() {
    final detailPoolId =
        (_visitDetail?.pool?.id ?? _visitDetail?.poolId)?.trim();
    if (detailPoolId != null && detailPoolId.isNotEmpty) {
      return detailPoolId;
    }
    if (widget.poolId != null && widget.poolId!.trim().isNotEmpty) {
      return widget.poolId!.trim();
    }
    try {
      final routesData = GetIt.I.get<StorageService>().todayRoutes?.data;
      return routesData
          ?.resolveLinkIds(
            visitId: _visitId ?? widget.visitId,
            customerName: widget.customerName,
          )
          .poolId;
    } catch (_) {}
    return null;
  }

  String? _resolveStopId() {
    final detailStopId = _visitDetail?.stop?.id?.trim();
    if (detailStopId != null && detailStopId.isNotEmpty) {
      return detailStopId;
    }
    try {
      final routesData = GetIt.I.get<StorageService>().todayRoutes?.data;
      return routesData
          ?.resolveLinkIds(
            visitId: _visitId ?? widget.visitId,
            poolId: _poolId ?? widget.poolId,
            customerName: widget.customerName,
          )
          .stopId;
    } catch (_) {}
    return null;
  }

  Future<void> _fetchVisitDetail() async {
    final id = _visitId;
    if (id == null || id.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await GetIt.I.get<Interactor>().getTechnicianVisitDetail(id);
      if (!mounted) return;

      final resolvedEtag = res.etag ?? res.data?.etag;
      if (resolvedEtag != null && resolvedEtag.isNotEmpty) {
        GetIt.I.get<StorageService>().setVisitEtag(id, resolvedEtag);
      }

      setState(() {
        _visitDetail = res.data;
        _poolId ??= _resolvePoolId();
        if (resolvedEtag != null && resolvedEtag.isNotEmpty) {
          _etag = resolvedEtag;
        }
        _isLoading = false;
      });

      if (_selectedTab == 1 && _poolEquipmentData == null && !_isLoadingPool) {
        _fetchPoolEquipment();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage =
            e is HttpException ? e.message : 'Unable to load stop details.';
      });
      if (_selectedTab == 1 && _poolEquipmentData == null && !_isLoadingPool) {
        _fetchPoolEquipment();
      }
    }
  }

  void _syncFromSessionOrFetch() {
    if (!mounted) return;
    final id = _visitId;
    if (id == null || id.isEmpty) return;
    final storage = GetIt.I.get<StorageService>();
    final session = storage.getVisitSession(id);
    if (session?.visitDetail != null) {
      setState(() {
        _visitDetail = session!.visitDetail;
        if (session.etag != null && session.etag!.isNotEmpty) {
          _etag = session.etag;
        }
        _poolId ??= _resolvePoolId();
      });
      return;
    }
    _fetchVisitDetail();
  }

  Future<void> _fetchPoolEquipment({bool force = false}) async {
    final id = _resolvePoolId();
    if (id == null || id.isEmpty) {
      debugPrint(
        'StopDetailInfoScreen: poolId unavailable (visitId=$_visitId, customer=${widget.customerName})',
      );
      if (!_isLoading &&
          mounted &&
          (_visitDetail != null ||
              GetIt.I.get<StorageService>().todayRoutes != null)) {
        setState(() {
          _poolError = 'Pool ID unavailable for this stop.';
        });
      }
      return;
    }
    if (!force && _isLoadingPool) return;
    _poolId = id;

    setState(() {
      _isLoadingPool = true;
      _poolError = null;
    });

    try {
      final res = GetIt.I.isRegistered<GetTechnicianPoolEquipment>()
          ? await GetIt.I.get<GetTechnicianPoolEquipment>()(id)
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .getPoolEquipment(id);
      if (!mounted) return;
      final loadedTypes = res.data?.equipmentTypes ?? const [];
      if (loadedTypes.isNotEmpty && GetIt.I.isRegistered<StorageService>()) {
        GetIt.I.get<StorageService>().equipmentTypes = loadedTypes;
      }
      setState(() {
        _poolEquipmentData = res.data;
        _isLoadingPool = false;
      });
    } catch (e) {
      debugPrint('StopDetailInfoScreen fetchPoolEquipment error: $e');
      if (!mounted) return;
      setState(() {
        _isLoadingPool = false;
        _poolError =
            e is HttpException ? e.message : 'Unable to load pool equipment.';
      });
    }
  }

  Future<void> _onRefresh() async {
    if (_selectedTab == 1) {
      await Future.wait([
        if (_visitId != null && _visitId!.isNotEmpty) _fetchVisitDetail(),
        _fetchPoolEquipment(force: true),
      ]);
    } else {
      await _fetchVisitDetail();
    }
  }

  String get _customerName =>
      _visitDetail?.customer?.name ?? widget.customerName;

  String? get _customerPhone => _visitDetail?.customer?.phone;

  String get _addressLine1 {
    final addr = _visitDetail?.address;
    if (addr != null) {
      final street = [addr.line1 ?? '', addr.line2 ?? '']
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .join(', ');
      if (street.isNotEmpty) return street;
    }
    return widget.address;
  }

  String get _cityStateZip {
    final addr = _visitDetail?.address;
    if (addr != null) return addr.cityStateZip;
    return widget.cityStateZip;
  }

  String get _fullAddressQuery {
    final apiFull = _visitDetail?.address?.fullAddress.trim() ?? '';
    if (apiFull.isNotEmpty) return apiFull;
    return [_addressLine1, _cityStateZip]
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .join(', ');
  }

  double? get _lat => _visitDetail?.address?.lat;
  double? get _lng => _visitDetail?.address?.lng;

  String? get _formattedGateChip {
    if (_visitDetail != null) {
      final raw = _visitDetail!.access?.gateCode?.trim();
      if (raw == null || raw.isEmpty) return null;
      return raw.toLowerCase().startsWith('gate') ? raw : 'Gate $raw';
    }
    final fallback = widget.gateCode.trim();
    if (fallback.isEmpty) return null;
    return fallback.toLowerCase().startsWith('gate')
        ? fallback
        : 'Gate $fallback';
  }

  bool get _hasDogOnSite {
    if (_visitDetail != null) {
      return _visitDetail!.access?.dogsOnSite == true;
    }
    final lower = widget.dogStatus.trim().toLowerCase();
    return lower.isNotEmpty &&
        lower.contains('dog') &&
        !lower.contains('no dog');
  }

  String? get _accessNotesText {
    if (_visitDetail != null) {
      final raw = _visitDetail!.access?.accessNotes?.trim();
      return (raw != null && raw.isNotEmpty) ? raw : null;
    }
    final fallback = widget.accessNote.trim();
    if (fallback.isEmpty) return null;
    return fallback.toLowerCase().startsWith('access:')
        ? fallback.substring(7).trim()
        : fallback;
  }

  int? get _healthScore =>
      _visitDetail != null ? _visitDetail!.healthScore : widget.healthScore;

  int get _serviceHistoryCount => _visitDetail?.counts?.serviceHistory ?? 0;

  int get _itemsNeededCount =>
      _visitDetail?.counts?.itemsNeeded ?? widget.itemsNeededCount;

  int get _workOrdersCount =>
      _visitDetail?.counts?.workOrders ?? widget.workOrdersCount;

  String get _visitStatus =>
      _visitDetail?.status?.toLowerCase().trim() ?? 'scheduled';

  Future<void> _dialCustomer() async {
    final phone = _customerPhone?.trim();
    if (phone == null || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No phone number on file for this customer.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    try {
      await GetIt.I.get<MiscService>().openPhoneDial(phone);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open dialer for $phone'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _openAddressInGoogleMaps() async {
    try {
      final locationService = GetIt.I.get<LocationService>();
      final queryAddr = _fullAddressQuery;
      if (queryAddr.isNotEmpty) {
        await locationService.openMapQuery(queryAddr);
        return;
      }
      if (_lat != null && _lng != null) {
        await locationService.openMap(_lat!, _lng!, label: _customerName);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open Google Maps.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _openMapsApp() async {
    try {
      final locationService = GetIt.I.get<LocationService>();
      if (_lat != null && _lng != null) {
        await locationService.openMap(_lat!, _lng!, label: _customerName);
        return;
      }

      final queryAddr = _fullAddressQuery;
      if (queryAddr.isNotEmpty) {
        await locationService.openMapQuery(queryAddr);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open maps application.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _onNavigatePressed() async {
    if (_isSendingOnMyWay) return;

    final id = _visitId;
    if (id == null || id.isEmpty) {
      await _openMapsApp();
      return;
    }

    _pendingOnMyWayIdempotencyKey ??= ApiService.generateUuidV4();
    setState(() {
      _isSendingOnMyWay = true;
    });

    try {
      final res = await GetIt.I.get<Interactor>().sendTechnicianOnMyWay(
            visitId: id,
            etaMinutes: 12,
            channel: 'sms',
            idempotencyKey: _pendingOnMyWayIdempotencyKey,
          );
      if (!mounted) return;

      _pendingOnMyWayIdempotencyKey = null;
      setState(() {
        _isSendingOnMyWay = false;
      });

      if (res.data?.sent == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sent "On my way" message to $_customerName.'),
            duration: const Duration(seconds: 2),
          ),
        );
      }

      await _openMapsApp();
    } catch (e) {
      if (!mounted) return;
      // Keep _pendingOnMyWayIdempotencyKey so retrying reuses the exact same key.
      setState(() {
        _isSendingOnMyWay = false;
      });
      final msg = e is HttpException
          ? e.message
          : 'Failed to notify customer. Tap Navigate to retry.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  String _formatVolume(num? volume, {String fallback = '10,000 gal'}) {
    if (volume == null) return fallback;
    final formatted = NumberFormat('#,###').format(volume.toInt());
    return '$formatted gal';
  }

  String _capitalizeLabel(String? raw, String fallback) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return fallback;
    return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
  }

  Widget _buildErrorBanner(String message, VoidCallback onRetry) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF0F0),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                color: const Color(0xFF901815),
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isInitialInfoLoading =
        _selectedTab == 0 && _isLoading && _visitDetail == null;
    final isInitialPoolLoading = _selectedTab == 1 &&
        (_isLoadingPool || _isLoading) &&
        _poolEquipmentData == null;
    if (isInitialInfoLoading || isInitialPoolLoading) {
      return const FullScreenLoader();
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar with circular back button, customer name, and 3-dots more menu
            _buildHeaderBar(),

            Expanded(
              child: RefreshIndicator(
                onRefresh: _onRefresh,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_errorMessage != null && _visitDetail == null)
                        _buildErrorBanner(_errorMessage!, _fetchVisitDetail),

                      // Segmented Selector: Info | Pool
                      _buildSegmentedTabSelector(),
                      16.verticalSpace,

                      if (_selectedTab == 0) ...[
                        // Customer Address Card (Phone + Location icons, Gate + Dog pills)
                        _buildCustomerAddressCard(),
                        if (_accessNotesText != null) ...[
                          14.verticalSpace,
                          // Amber Access Notice Banner
                          _buildAccessNoticeBanner(_accessNotesText!),
                        ],
                        16.verticalSpace,

                        // Pool Health Score Card
                        _buildPoolHealthScoreCard(),
                        14.verticalSpace,

                        // Actions List Card (Service history, Items needed, Work orders)
                        _buildActionsListCard(),
                        24.verticalSpace,

                        // Action Buttons Row: Navigate & Start Job / Continue
                        _buildActionButtonsRow(),
                        16.verticalSpace,

                        // Footer Briefing Note
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          child: RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 12.sp,
                                color: AppColors.textGrey,
                                height: 1.45,
                              ),
                              children: const [
                                TextSpan(text: 'You get a '),
                                TextSpan(
                                  text: '30-second brief',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                TextSpan(
                                  text:
                                      ' on what changed since last visit before the task clock starts. Your paid day began when you left the office.',
                                ),
                              ],
                            ),
                          ),
                        ),
                        20.verticalSpace,
                      ] else ...[
                        if (_poolError != null && _poolEquipmentData == null)
                          _buildErrorBanner(
                            _poolError!,
                            () => _fetchPoolEquipment(force: true),
                          ),

                        // Pool Specifications Card
                        _buildPoolSpecsCard(),
                        20.verticalSpace,

                        // Equipment — digital passport Title
                        Text(
                          'Equipment — digital passport',
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkNavy,
                          ),
                        ),
                        12.verticalSpace,

                        // Equipment Digital Passport Card
                        _buildEquipmentPassportCard(),
                        16.verticalSpace,

                        // Add Equipment Button
                        _buildAddEquipmentButton(),
                        24.verticalSpace,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Circular Back Button
          InkWell(
            onTap: () => Navigator.of(context).maybePop(),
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
                  Icons.arrow_back_ios_new_rounded,
                  size: 18.w,
                  color: AppColors.darkNavy,
                ),
              ),
            ),
          ),

          // Centered Customer Name or Name · Pool
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: Text(
                _selectedTab == 1 ? '$_customerName · Pool' : _customerName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkNavy,
                ),
              ),
            ),
          ),

          // 3-dots More Menu Button
          InkWell(
            onTap: () {
              StopDetailOptionsBottomSheet.show(
                context,
                customerName: _customerName,
                onCustomerUnavailable: () {
                  final storage = GetIt.I.get<StorageService>();
                  storage.isRouteUpdated = true;
                  Navigator.of(context).maybePop(true);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                          'Customer marked unavailable. Route re-planned on server.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                onSkipStop: () {
                  Navigator.of(context).maybePop(true);
                },
                onMessageOffice: () {
                  // handle message office action
                },
              );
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
                  Icons.more_vert_rounded,
                  size: 20.w,
                  color: AppColors.darkNavy,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedTabSelector() {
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
          // Info Tab
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _selectedTab = 0),
              borderRadius: BorderRadius.circular(20.r),
              child: Container(
                decoration: BoxDecoration(
                  color: _selectedTab == 0
                      ? AppColors.primaryBlue
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Center(
                  child: Text(
                    'Info',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w700,
                      color: _selectedTab == 0
                          ? AppColors.white
                          : AppColors.darkNavy,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Pool Tab
          Expanded(
            child: InkWell(
              onTap: () {
                setState(() => _selectedTab = 1);
                if (_poolEquipmentData == null && !_isLoadingPool) {
                  _fetchPoolEquipment();
                }
              },
              borderRadius: BorderRadius.circular(20.r),
              child: Container(
                decoration: BoxDecoration(
                  color: _selectedTab == 1
                      ? AppColors.primaryBlue
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Center(
                  child: Text(
                    'Pool',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w700,
                      color: _selectedTab == 1
                          ? AppColors.white
                          : AppColors.darkNavy,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerAddressCard() {
    final gateChip = _formattedGateChip;
    final showDogChip = _hasDogOnSite;
    final showChipsRow = gateChip != null || showDogChip;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _addressLine1,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkNavy,
                      ),
                    ),
                    if (_cityStateZip.isNotEmpty) ...[
                      3.verticalSpace,
                      Text(
                        _cityStateZip,
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              10.horizontalSpace,

              // Circular Phone Action Icon
              InkWell(
                onTap: _dialCustomer,
                borderRadius: BorderRadius.circular(18.r),
                child: Container(
                  width: 38.w,
                  height: 38.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7FAFD),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFEBF1F7), width: 1),
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      AppAssets.icPhone,
                      width: 17.w,
                      height: 17.w,
                      colorFilter: ColorFilter.mode(
                        (_customerPhone != null && _customerPhone!.isNotEmpty)
                            ? AppColors.darkNavy
                            : AppColors.textGrey,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
              8.horizontalSpace,

              // Circular Location / Directions Icon
              InkWell(
                onTap: _openAddressInGoogleMaps,
                borderRadius: BorderRadius.circular(18.r),
                child: Container(
                  width: 38.w,
                  height: 38.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7FAFD),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFEBF1F7), width: 1),
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      AppAssets.icLocation,
                      width: 18.w,
                      height: 18.w,
                      colorFilter: const ColorFilter.mode(
                        AppColors.darkNavy,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (showChipsRow) ...[
            14.verticalSpace,
            const Divider(height: 1, thickness: 1, color: Color(0xFFF0F3F6)),
            12.verticalSpace,

            // Gate Code & Dog status pill tags
            Wrap(
              spacing: 10.w,
              runSpacing: 8.h,
              children: [
                if (gateChip != null)
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBF1F8),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          AppAssets.icLock,
                          width: 13.w,
                          height: 13.w,
                          colorFilter: const ColorFilter.mode(
                            AppColors.textGrey,
                            BlendMode.srcIn,
                          ),
                        ),
                        6.horizontalSpace,
                        Text(
                          gateChip,
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (showDogChip)
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBF1F8),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          AppAssets.icAlert,
                          width: 13.w,
                          height: 13.w,
                          colorFilter: const ColorFilter.mode(
                            AppColors.textGrey,
                            BlendMode.srcIn,
                          ),
                        ),
                        6.horizontalSpace,
                        Text(
                          'Dog on site',
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAccessNoticeBanner(String note) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9EE),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFFFECCC), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: SvgPicture.asset(
              AppAssets.icAlert,
              width: 14.w,
              height: 14.w,
              colorFilter: const ColorFilter.mode(
                Color(0xFFB57008),
                BlendMode.srcIn,
              ),
            ),
          ),
          8.horizontalSpace,
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 12.sp,
                  color: const Color(0xFF7A4D05),
                  height: 1.4,
                ),
                children: [
                  const TextSpan(
                    text: 'Access: ',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  TextSpan(text: note),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPoolHealthScoreCard() {
    final score = _healthScore;
    final poolId = _resolvePoolId();
    final visitId = _visitId;
    final canOpen = score != null ||
        (poolId != null && poolId.isNotEmpty) ||
        (visitId != null && visitId.isNotEmpty);

    return InkWell(
      onTap: !canOpen
          ? null
          : () {
              Navigator.of(context).pushNamed(
                Routes.techPoolHealth,
                arguments: {
                  'poolId': poolId,
                  'visitId': visitId,
                  'customerName': _customerName,
                  'overallScore': score,
                },
              );
            },
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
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
        child: Row(
          children: [
            // Green heart icon in mint rounded container
            Container(
              width: 44.w,
              height: 44.w,
              decoration: BoxDecoration(
                color: const Color(0xFFE2F6EC),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Center(
                child: SvgPicture.asset(
                  AppAssets.icHeart,
                  width: 22.w,
                  height: 22.w,
                  colorFilter: const ColorFilter.mode(
                    Color(0xFF0F7645),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            14.horizontalSpace,

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pool health score',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textGrey,
                    ),
                  ),
                  2.verticalSpace,
                  if (score != null)
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '$score ',
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 19.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkNavy,
                            ),
                          ),
                          TextSpan(
                            text: '/ 100',
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textGrey,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Text(
                      'No water test yet',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 15.5.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkNavy,
                      ),
                    ),
                ],
              ),
            ),

            if (canOpen)
              Icon(
                Icons.chevron_right_rounded,
                size: 22.w,
                color: const Color(0xFF9AA5B5),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsListCard() {
    final historyCount = _serviceHistoryCount;
    final itemsCount = _itemsNeededCount;
    final woCount = _workOrdersCount;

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
        children: [
          // 1. Service history
          _buildActionRow(
            icon: SvgPicture.asset(
              AppAssets.icClock,
              width: 19.w,
              height: 19.w,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryBlue,
                BlendMode.srcIn,
              ),
            ),
            title: 'Service history',
            badgeText: historyCount > 0 ? '$historyCount' : null,
            badgeColor: const Color(0xFFEBF1F8),
            badgeTextColor: AppColors.darkNavy,
            onTap: () {
              Navigator.of(context).pushNamed(
                Routes.technicianServiceHistory,
                arguments: {
                  if (_visitDetail?.customer?.id != null &&
                      _visitDetail!.customer!.id!.trim().isNotEmpty)
                    'customerId': _visitDetail!.customer!.id!.trim(),
                  'customerName': _customerName,
                  if (_poolId != null) 'poolId': _poolId,
                },
              );
            },
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF0F3F6)),

          // 2. Items needed
          _buildActionRow(
            icon: SvgPicture.asset(
              AppAssets.icShoppingList,
              width: 19.w,
              height: 19.w,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryBlue,
                BlendMode.srcIn,
              ),
            ),
            title: 'Items needed',
            badgeText: itemsCount > 0 ? '$itemsCount' : null,
            badgeColor: const Color(0xFFFFF1D6),
            badgeTextColor: const Color(0xFFC07000),
            onTap: () {
              final resolvedStopId = _resolveStopId();
              Navigator.of(context).pushNamed(
                Routes.shoppingList,
                arguments: {
                  if (resolvedStopId != null) 'stopId': resolvedStopId,
                  if (_visitId != null && _visitId!.isNotEmpty)
                    'visitId': _visitId,
                  'customerName': widget.customerName,
                },
              ).then((_) {
                if (mounted && _visitId != null && _visitId!.isNotEmpty) {
                  _fetchVisitDetail();
                }
              });
            },
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF0F3F6)),

          // 3. Work orders -> Opens T16 filtered to this customer
          _buildActionRow(
            icon: SvgPicture.asset(
              AppAssets.icWrench,
              width: 19.w,
              height: 19.w,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryBlue,
                BlendMode.srcIn,
              ),
            ),
            title: 'Work orders',
            badgeText: woCount > 0 ? '$woCount' : null,
            badgeColor: const Color(0xFFE2EDFE),
            badgeTextColor: AppColors.primaryBlue,
            onTap: () {
              Navigator.of(context).pushNamed(
                Routes.workOrders,
                arguments: {
                  'customerName': _customerName,
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionRow({
    required Widget icon,
    required String title,
    String? badgeText,
    Color? badgeColor,
    Color? badgeTextColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFFEDF4FE),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Center(child: icon),
            ),
            14.horizontalSpace,
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkNavy,
                ),
              ),
            ),
            if (badgeText != null) ...[
              Container(
                constraints: BoxConstraints(minWidth: 22.w),
                height: 22.w,
                padding: EdgeInsets.symmetric(horizontal: 6.w),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: badgeColor ?? const Color(0xFFE2EDFE),
                  borderRadius: BorderRadius.circular(11.r),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: badgeTextColor ?? AppColors.primaryBlue,
                  ),
                ),
              ),
              10.horizontalSpace,
            ],
            Icon(
              Icons.chevron_right_rounded,
              size: 22.w,
              color: const Color(0xFF9AA5B5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtonsRow() {
    final status = _visitStatus;
    final hideJobButton = status == 'completed' || status == 'done';

    return Row(
      children: [
        // Navigate button (white pill) -> POST on-my-way then open Maps
        Expanded(
          child: Container(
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
                onTap: _isSendingOnMyWay ? null : _onNavigatePressed,
                borderRadius: BorderRadius.circular(26.r),
                child: Center(
                  child: _isSendingOnMyWay
                      ? SizedBox(
                          width: 18.w,
                          height: 18.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.darkNavy,
                          ),
                        )
                      : Text(
                          'Navigate',
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 15.5.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkNavy,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
        if (!hideJobButton) ...[
          14.horizontalSpace,

          // Start Job (T34 · Before you start / Start the job)
          Expanded(
            child: SizedBox(
              height: 52.h,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    Routes.techStopBriefing,
                    arguments: {
                      'visitId': _visitId,
                      'etag': _etag,
                      'customerName': _customerName,
                      'address': _addressLine1,
                      'gateCode': _formattedGateChip ?? '',
                      'dogStatus':
                          _hasDogOnSite ? 'Dog on site' : 'No dog on site',
                      'visitData': _visitDetail,
                    },
                  ).then((_) => _syncFromSessionOrFetch());
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26.r),
                  ),
                ),
                child: Text(
                  'Start Job',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 15.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  // -------------------------------------------------------------
  // POOL TAB WIDGETS (T7)
  // -------------------------------------------------------------

  /// Card 1: Pool Specifications (Volume, Sanitiser, Surface)
  Widget _buildPoolSpecsCard() {
    final pool = _poolEquipmentData?.pool ?? _visitDetail?.pool;
    final hasPoolData = pool != null;
    final volumeText = _formatVolume(
      pool?.volumeGallons,
      fallback: hasPoolData ? '—' : '10,000 gal',
    );
    final sanitizerText = _capitalizeLabel(
      pool?.sanitizer,
      hasPoolData ? '—' : 'Salt / chlorine',
    );
    final surfaceText = _capitalizeLabel(
      pool?.surface,
      hasPoolData ? '—' : 'Plaster',
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          if (pool?.name != null && pool!.name!.trim().isNotEmpty) ...[
            _buildSpecRow('Pool', pool.name!.trim()),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              child: const Divider(height: 1, color: Color(0xFFF0F3F7)),
            ),
          ],
          _buildSpecRow('Volume', volumeText),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: const Divider(height: 1, color: Color(0xFFF0F3F7)),
          ),
          _buildSpecRow('Sanitiser', sanitizerText),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: const Divider(height: 1, color: Color(0xFFF0F3F7)),
          ),
          _buildSpecRow('Surface', surfaceText),
        ],
      ),
    );
  }

  Widget _buildSpecRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 14.5.sp,
            color: const Color(0xFF7D8A99),
            fontWeight: FontWeight.w400,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 15.sp,
            color: AppColors.darkNavy,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  /// Card 2: Equipment — digital passport
  Widget _buildEquipmentPassportCard() {
    final data = _poolEquipmentData;

    if (data == null && (_isLoading || _isLoadingPool || _poolError != null)) {
      return const SizedBox.shrink();
    }

    final rowBuilders = <Widget Function(bool isTop, bool isBottom)>[];

    if (data != null) {
      final installedItems = data.equipment ?? const <PoolEquipmentItemModel>[];
      final installedKeys = installedItems
          .map((e) => (e.type ?? '').trim().toLowerCase())
          .where((k) => k.isNotEmpty)
          .toSet();

      for (final eq in installedItems) {
        rowBuilders.add(
          (isTop, isBottom) => _buildInstalledEquipmentRow(
            eq,
            isTopRounded: isTop,
            isBottomRounded: isBottom,
          ),
        );
      }

      for (final typeOpt in data.equipmentTypes ?? const []) {
        final key = (typeOpt.key ?? '').trim().toLowerCase();
        if (key.isEmpty || installedKeys.contains(key)) continue;
        final label = typeOpt.label?.trim().isNotEmpty == true
            ? typeOpt.label!.trim()
            : EquipmentFormatters.formatTypeKey(key);
        rowBuilders.add(
          (isTop, isBottom) => _buildNotInstalledRow(
            title: label,
            isTopRounded: isTop,
            isBottomRounded: isBottom,
          ),
        );
      }
    } else if (_resolvePoolId() == null) {
      rowBuilders.addAll(_buildFallbackEquipmentRows());
    }

    if (rowBuilders.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 20.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08102A50),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          'No equipment recorded for this pool yet.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 13.5.sp,
            color: const Color(0xFF7D8A99),
          ),
        ),
      );
    }

    final children = <Widget>[];
    for (var i = 0; i < rowBuilders.length; i++) {
      if (i > 0) {
        children.add(
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: const Divider(height: 1, color: Color(0xFFF0F3F7)),
          ),
        );
      }
      children.add(rowBuilders[i](i == 0, i == rowBuilders.length - 1));
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildInstalledEquipmentRow(
    PoolEquipmentItemModel eq, {
    required bool isTopRounded,
    required bool isBottomRounded,
  }) {
    final title = EquipmentFormatters.resolveTypeLabel(
      eq.type,
      _poolEquipmentData?.equipmentTypes,
    );
    final makeModel = [eq.brand, eq.model]
        .whereType<String>()
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .join(' ');
    final installedYear = EquipmentFormatters.extractYear(eq.installedDate);
    final warrantyYear = EquipmentFormatters.extractYear(eq.warrantyExpiryDate);
    final isExpired =
        EquipmentFormatters.isWarrantyExpired(eq.warrantyStatus);

    final leadingParts = <String>[
      if (makeModel.isNotEmpty) makeModel,
      if (installedYear != null) 'installed $installedYear',
    ];
    final baseText = leadingParts.join(' · ');

    String? warrantyText;
    if (warrantyYear != null) {
      warrantyText = 'warranty to $warrantyYear';
    } else if (isExpired) {
      warrantyText = 'warranty expired';
    }

    final subtitleSpans = <InlineSpan>[];
    if (baseText.isNotEmpty) {
      subtitleSpans.add(TextSpan(text: baseText));
    }
    if (warrantyText != null) {
      if (baseText.isNotEmpty) {
        subtitleSpans.add(const TextSpan(text: ' · '));
      }
      subtitleSpans.add(
        TextSpan(
          text: warrantyText,
          style: isExpired
              ? const TextStyle(
                  color: Color(0xFFC5221F),
                  fontWeight: FontWeight.w600,
                )
              : null,
        ),
      );
    }
    if (subtitleSpans.isEmpty) {
      subtitleSpans.add(const TextSpan(text: 'Details available'));
    }

    final conditionStyle =
        EquipmentFormatters.resolveCondition(eq.condition);

    return _buildEquipmentItemRow(
      title: title,
      subtitleSpan: TextSpan(children: subtitleSpans),
      status: conditionStyle.label,
      statusBgColor: conditionStyle.bgColor,
      statusTextColor: conditionStyle.textColor,
      hasChevron: true,
      isTopRounded: isTopRounded,
      isBottomRounded: isBottomRounded,
      onTap: () {
        Navigator.of(context).pushNamed(
          Routes.techEquipmentDetail,
          arguments: {
            'equipmentId': eq.id,
            'equipmentTypes': _poolEquipmentData?.equipmentTypes,
            'title': title,
            'makeModel': makeModel.isNotEmpty ? makeModel : title,
            'serial': (eq.serialNumber?.trim().isNotEmpty == true)
                ? eq.serialNumber!.trim()
                : '—',
            'fittedDate':
                EquipmentFormatters.formatFittedDate(eq.installedDate),
            'warranty': EquipmentFormatters.formatWarrantyUntil(
              eq.warrantyExpiryDate,
              eq.warrantyStatus,
            ),
            'condition': conditionStyle.label ?? '',
            'conditionBgColor': conditionStyle.bgColor,
            'conditionTextColor': conditionStyle.textColor,
            'adviceNotice':
                (eq.notes?.trim().isNotEmpty == true) ? eq.notes!.trim() : null,
          },
        ).then((_) {
          if (mounted && _selectedTab == 1) {
            _fetchPoolEquipment(force: true);
          }
        });
      },
    );
  }

  Widget _buildNotInstalledRow({
    required String title,
    required bool isTopRounded,
    required bool isBottomRounded,
  }) {
    return _buildEquipmentItemRow(
      title: title,
      subtitle: 'Not installed',
      isMuted: true,
      status: null,
      trailingWidget: Text(
        '—',
        style: TextStyle(
          fontFamily: AppTypography.poppinsFont,
          fontSize: 18.sp,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF9AA5B5),
        ),
      ),
      isTopRounded: isTopRounded,
      isBottomRounded: isBottomRounded,
      onTap: null,
    );
  }

  List<Widget Function(bool isTop, bool isBottom)>
      _buildFallbackEquipmentRows() {
    return [
      (isTop, isBottom) => _buildEquipmentItemRow(
            title: 'Pump',
            subtitle: 'Hayward TriStar · installed 2026',
            status: 'OK',
            statusBgColor: const Color(0xFFE2F6EC),
            statusTextColor: const Color(0xFF0F7645),
            hasChevron: true,
            isTopRounded: isTop,
            isBottomRounded: isBottom,
            onTap: () {
              Navigator.of(context).pushNamed(
                Routes.techEquipmentDetail,
                arguments: {
                  'title': 'Pump',
                  'makeModel': 'Hayward TriStar VS 950',
                  'serial': 'SP3206VSP-4491',
                  'fittedDate': '12 Jan 2026',
                  'warranty': 'Until Jan 2029',
                  'condition': 'OK',
                  'conditionBgColor': const Color(0xFFE2F6EC),
                  'conditionTextColor': const Color(0xFF0F7645),
                  'adviceNotice': null,
                },
              );
            },
          ),
      (isTop, isBottom) => _buildEquipmentItemRow(
            title: 'Filter',
            subtitle: 'Pentair Clean & Clear',
            status: 'OK',
            statusBgColor: const Color(0xFFE2F6EC),
            statusTextColor: const Color(0xFF0F7645),
            hasChevron: true,
            isTopRounded: isTop,
            isBottomRounded: isBottom,
            onTap: () {
              Navigator.of(context).pushNamed(
                Routes.techEquipmentDetail,
                arguments: {
                  'title': 'Filter',
                  'makeModel': 'Pentair Clean & Clear Plus 420',
                  'serial': 'CCP420-1982',
                  'fittedDate': '05 Sep 2024',
                  'warranty': 'Until Sep 2027',
                  'condition': 'OK',
                  'conditionBgColor': const Color(0xFFE2F6EC),
                  'conditionTextColor': const Color(0xFF0F7645),
                  'adviceNotice': null,
                },
              );
            },
          ),
      (isTop, isBottom) => _buildEquipmentItemRow(
            title: 'Salt cell',
            subtitle: '2025 · warranty to 2028',
            status: 'Watch',
            statusBgColor: const Color(0xFFFEF3E2),
            statusTextColor: const Color(0xFFB57008),
            hasChevron: true,
            isTopRounded: isTop,
            isBottomRounded: isBottom,
            onTap: () {
              Navigator.of(context).pushNamed(
                Routes.techEquipmentDetail,
                arguments: {
                  'title': 'Salt cell',
                  'makeModel': 'Hayward T-Cell-15',
                  'serial': 'TC15-88213',
                  'fittedDate': '14 Mar 2025',
                  'warranty': 'Until Mar 2028',
                  'condition': 'Watch',
                  'conditionBgColor': const Color(0xFFFEF3E2),
                  'conditionTextColor': const Color(0xFFB57008),
                  'adviceNotice':
                      '14 months old. Cell output drops noticeably after about 3 years — worth quoting a replacement before next season.',
                },
              );
            },
          ),
      (isTop, isBottom) => _buildNotInstalledRow(
            title: 'Heater',
            isTopRounded: isTop,
            isBottomRounded: isBottom,
          ),
    ];
  }

  Widget _buildEquipmentItemRow({
    required String title,
    String? subtitle,
    InlineSpan? subtitleSpan,
    bool isMuted = false,
    String? status,
    Color? statusBgColor,
    Color? statusTextColor,
    bool hasChevron = false,
    Widget? trailingWidget,
    bool isTopRounded = false,
    bool isBottomRounded = false,
    VoidCallback? onTap,
  }) {
    final subtitleStyle = TextStyle(
      fontFamily: AppTypography.poppinsFont,
      fontSize: 12.5.sp,
      color: const Color(0xFF7D8A99),
      fontWeight: FontWeight.w400,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.vertical(
          top: isTopRounded ? Radius.circular(16.r) : Radius.zero,
          bottom: isBottomRounded ? Radius.circular(16.r) : Radius.zero,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            children: [
              // Wrench icon in rounded square
              Container(
                width: 42.w,
                height: 42.w,
                decoration: BoxDecoration(
                  color: isMuted
                      ? const Color(0xFFF2F5F9)
                      : const Color(0xFFEDF4FE),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Center(
                  child: SvgPicture.asset(
                    AppAssets.icWrench,
                    width: 20.w,
                    height: 20.w,
                    colorFilter: ColorFilter.mode(
                      isMuted ? const Color(0xFF9AA5B5) : AppColors.primaryBlue,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              14.horizontalSpace,

              // Equipment Title and Subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: isMuted
                            ? const Color(0xFF7D8A99)
                            : AppColors.darkNavy,
                      ),
                    ),
                    3.verticalSpace,
                    if (subtitleSpan != null)
                      Text.rich(
                        subtitleSpan,
                        style: subtitleStyle,
                      )
                    else
                      Text(
                        subtitle ?? '',
                        style: subtitleStyle,
                      ),
                  ],
                ),
              ),
              8.horizontalSpace,

              // Status Pill (e.g. OK / Watch / Replace)
              if (status != null && status.isNotEmpty) ...[
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: statusBgColor ?? const Color(0xFFE2F6EC),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: statusTextColor ?? const Color(0xFF0F7645),
                    ),
                  ),
                ),
                6.horizontalSpace,
              ],

              // Trailing chevron or dash
              if (trailingWidget != null)
                trailingWidget
              else if (hasChevron)
                Icon(
                  Icons.chevron_right_rounded,
                  size: 22.w,
                  color: const Color(0xFF9AA5B5),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Button 3: + Add Equipment (white rounded button)
  Widget _buildAddEquipmentButton() {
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
            Navigator.of(context).pushNamed(
              Routes.techAddEquipment,
              arguments: {
                'poolId': _resolvePoolId(),
                'equipmentTypes': _poolEquipmentData?.equipmentTypes,
              },
            ).then((result) {
              if (!mounted) return;
              if (result is PoolEquipmentItemModel) {
                final existingList =
                    _poolEquipmentData?.equipment ?? <PoolEquipmentItemModel>[];
                final deduplicated = existingList
                    .where((e) =>
                        e.id == null || result.id == null || e.id != result.id)
                    .toList();
                setState(() {
                  if (_poolEquipmentData != null) {
                    _poolEquipmentData!.equipment = [result, ...deduplicated];
                  } else {
                    _poolEquipmentData = TechnicianPoolEquipmentData(
                      equipment: [result],
                      equipmentTypes:
                          GetIt.I.isRegistered<StorageService>()
                              ? GetIt.I.get<StorageService>().equipmentTypes
                              : null,
                    );
                  }
                });
                _fetchPoolEquipment(force: true);
              } else if (result == true) {
                _fetchPoolEquipment(force: true);
              }
            });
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
              6.horizontalSpace,
              Text(
                'Add Equipment',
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
}
