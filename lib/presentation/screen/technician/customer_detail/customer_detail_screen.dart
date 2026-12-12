import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_customer_detail_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_customer_detail_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/misc.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'widgets/customer_detail_header_bar.dart';

/// Screen: "T23 · Customer detail"
/// Loads GET /api/mob/technician/customers/{id} on open and binds contact actions,
/// pool health, address, plan frequency, next visit weekday, open work orders,
/// items needed badges, and inactive status pill.
class CustomerDetailScreen extends StatefulWidget {
  final String? customerId;
  final String name;
  final String address;
  final String frequency;
  final int? healthScore;
  final String nextVisit;
  final int workOrdersCount;
  final int shoppingItemsCount;
  final String? visitId;
  final String? poolId;
  final String? contractId;

  const CustomerDetailScreen({
    super.key,
    this.customerId,
    this.name = 'Alicia Keys',
    this.address = '26 Marina Way',
    this.frequency = 'weekly',
    this.healthScore = 92,
    this.nextVisit = 'Mon',
    this.workOrdersCount = 1,
    this.shoppingItemsCount = 2,
    this.visitId,
    this.poolId,
    this.contractId,
  });

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  String? _customerId;
  TechnicianCustomerDetailData? _detailData;
  int _selectedPoolIndex = 0;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _customerId = _resolveCustomerId();
    if (_customerId != null && _customerId!.isNotEmpty) {
      _fetchCustomerDetail(showFullLoader: true);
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

      final nameLower = widget.name.trim().toLowerCase();
      if (nameLower.isNotEmpty) {
        for (final c in customers) {
          if (c.name?.trim().toLowerCase() == nameLower &&
              (c.customerId?.trim().isNotEmpty ?? false)) {
            return c.customerId!.trim();
          }
        }
      }
    } catch (_) {}
    return null;
  }

  Future<TechnicianCustomerDetailResModel> _callGetCustomerDetail(String id) {
    if (GetIt.I.isRegistered<GetTechnicianCustomerDetail>()) {
      return GetIt.I.get<GetTechnicianCustomerDetail>()(id);
    }
    return TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
        .getCustomerDetail(id);
  }

  Future<void> _fetchCustomerDetail({bool showFullLoader = false}) async {
    final id = _customerId;
    if (id == null || id.isEmpty) return;

    if (showFullLoader || _detailData == null) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final res = await _callGetCustomerDetail(id);
      if (!mounted) return;
      final data = res.data;
      int initialPoolIndex = 0;
      if (data != null &&
          data.pools.isNotEmpty &&
          widget.poolId != null &&
          widget.poolId!.trim().isNotEmpty) {
        final matchIdx = data.pools.indexWhere(
          (p) => p.id?.trim() == widget.poolId!.trim(),
        );
        if (matchIdx >= 0) {
          initialPoolIndex = matchIdx;
        }
      }

      setState(() {
        _detailData = data;
        _selectedPoolIndex = initialPoolIndex;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      final message = _extractErrorMessage(e);
      setState(() {
        _isLoading = false;
        if (_detailData == null) {
          _errorMessage = message;
        }
      });
      if (_detailData != null) {
        _showSnackBar(message);
      }
    }
  }

  String _extractErrorMessage(Object error) {
    if (error is ApiException) return error.message;
    if (error is HttpException) return error.message;
    if (error is SocketException) return 'Internet not connected';
    return 'Unable to load customer details.';
  }

  CustomerDetailPoolModel? get _selectedPool {
    final pools = _detailData?.pools ?? const <CustomerDetailPoolModel>[];
    if (pools.isEmpty) return null;
    if (_selectedPoolIndex >= 0 && _selectedPoolIndex < pools.length) {
      return pools[_selectedPoolIndex];
    }
    return pools.first;
  }

  String get _displayName =>
      (_detailData?.name != null && _detailData!.name!.trim().isNotEmpty)
          ? _detailData!.name!.trim()
          : widget.name;

  String get _displayAddress {
    final poolAddr = _selectedPool?.address?.displayLine;
    if (poolAddr != null && poolAddr.isNotEmpty) return poolAddr;
    if (_detailData != null) return 'No address yet';
    return widget.address;
  }

  String get _displayFrequency {
    final planFreq = _selectedPool?.plan?.frequency?.trim();
    if (planFreq != null && planFreq.isNotEmpty) return planFreq;
    if (_detailData != null) return '';
    return widget.frequency;
  }

  bool get _isInactive => _detailData != null && !_detailData!.active;

  int? get _displayHealthScore =>
      _detailData != null ? _selectedPool?.healthScore : widget.healthScore;

  String get _displayNextVisit {
    if (_detailData == null) return widget.nextVisit;
    final rawDate = _detailData!.nextVisit?.date?.trim();
    if (rawDate == null || rawDate.isEmpty) return 'Not scheduled';
    try {
      final parsed = DateTime.parse(rawDate).toLocal();
      return DateFormat('EEE').format(parsed);
    } catch (_) {
      return rawDate;
    }
  }

  int get _displayWorkOrdersCount => _detailData != null
      ? _detailData!.openWorkOrders
      : widget.workOrdersCount;

  int get _displayItemsNeededCount => _detailData != null
      ? _detailData!.itemsNeeded
      : widget.shoppingItemsCount;

  String? get _phoneNumber => _detailData?.phone?.trim();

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

  String _sanitizePhone(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    return cleaned.isNotEmpty ? cleaned : phone.trim();
  }

  Future<void> _dialPhone(String phone) async {
    final sanitized = _sanitizePhone(phone);
    try {
      if (GetIt.I.isRegistered<MiscService>()) {
        await GetIt.I.get<MiscService>().openPhoneDial(sanitized);
      } else {
        await launchUrl(
          Uri.parse('tel:$sanitized'),
          mode: LaunchMode.externalApplication,
        );
      }
    } catch (_) {
      _showSnackBar('Unable to place a call on this device.');
    }
  }

  Future<void> _sendSms(String phone) async {
    final service = GetIt.I.isRegistered<MiscService>()
        ? GetIt.I.get<MiscService>()
        : MiscService();
    final opened = await service.openSms(phone);
    if (!opened) {
      _showSnackBar('Unable to open messaging app.');
    }
  }

  void _onPhoneIconPressed() {
    final phone = _phoneNumber;
    if (phone == null || phone.isEmpty) {
      _showSnackBar('No phone number on file for this customer.');
      return;
    }
    _dialPhone(phone);
  }

  Future<void> _onCallTextCustomerPressed() async {
    final phone = _phoneNumber;
    if (phone == null || phone.isEmpty) {
      _showSnackBar('No phone number on file for this customer.');
      return;
    }

    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _displayName,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
                12.verticalSpace,
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.phone_outlined,
                    color: AppColors.primaryBlue,
                  ),
                  title: Text(
                    'Call $phone',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => Navigator.of(sheetContext).pop('call'),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.sms_outlined,
                    color: AppColors.primaryBlue,
                  ),
                  title: Text(
                    'Text message $phone',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => Navigator.of(sheetContext).pop('sms'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) return;
    if (action == 'call') {
      await _dialPhone(phone);
    } else if (action == 'sms') {
      await _sendSms(phone);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            CustomerDetailHeaderBar(
              title: _displayName,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: _isLoading && _detailData == null
                  ? const FullScreenLoader()
                  : _errorMessage != null && _detailData == null
                      ? _buildErrorState()
                      : RefreshIndicator(
                          onRefresh: _fetchCustomerDetail,
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 20.w,
                              vertical: 8.h,
                            ),
                            child: Column(
                              children: [
                                _buildProfileCard(),
                                if ((_detailData?.pools.length ?? 0) > 1) ...[
                                  12.verticalSpace,
                                  _buildPoolSelector(),
                                ],
                                16.verticalSpace,
                                _buildStatCardsRow(),
                                16.verticalSpace,
                                _buildMenuCard(),
                                24.verticalSpace,
                                _buildCallTextButton(),
                                20.verticalSpace,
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

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _errorMessage ?? 'Unable to load customer details.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 14.sp,
                color: const Color(0xFF64748B),
              ),
            ),
            16.verticalSpace,
            ElevatedButton(
              onPressed: () => _fetchCustomerDetail(showFullLoader: true),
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

  Widget _buildPoolSelector() {
    final pools = _detailData!.pools;
    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(pools.length, (idx) {
            final pool = pools[idx];
            final selected = idx == _selectedPoolIndex;
            return Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: ChoiceChip(
                label: Text(
                  pool.name?.trim().isNotEmpty == true
                      ? pool.name!.trim()
                      : 'Pool ${idx + 1}',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: selected ? AppColors.white : AppColors.darkNavy,
                  ),
                ),
                selected: selected,
                selectedColor: AppColors.primaryBlue,
                backgroundColor: AppColors.white,
                side: BorderSide(
                  color: selected
                      ? AppColors.primaryBlue
                      : const Color(0xFFE2E8F0),
                ),
                onSelected: (_) => setState(() => _selectedPoolIndex = idx),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    final freq = _displayFrequency;
    final subtitleText =
        freq.isNotEmpty ? '$_displayAddress · $freq' : _displayAddress;
    final hasPhone = _phoneNumber != null && _phoneNumber!.isNotEmpty;

    return Container(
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
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              color: const Color(0xFFEDF4FE),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Center(
              child: SvgPicture.asset(
                AppAssets.icProfile,
                width: 24.w,
                height: 24.w,
                colorFilter: const ColorFilter.mode(
                  AppColors.primaryBlue,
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
                  _displayName,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
                if (_isInactive) ...[
                  4.verticalSpace,
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 2.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F3F7),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Text(
                      'Inactive',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF5A6B82),
                      ),
                    ),
                  ),
                ],
                4.verticalSpace,
                Text(
                  subtitleText,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.5.sp,
                    color: AppColors.textGrey,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          10.horizontalSpace,
          InkWell(
            onTap: _onPhoneIconPressed,
            borderRadius: BorderRadius.circular(20.r),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFFF7FAFD),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFEFF2F6), width: 1),
              ),
              child: Center(
                child: Icon(
                  Icons.phone_outlined,
                  size: 20.w,
                  color: hasPhone ? AppColors.darkNavy : const Color(0xFFA0AEC0),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCardsRow() {
    final score = _displayHealthScore;
    final Color scoreColor;
    if (score == null) {
      scoreColor = AppColors.textGrey;
    } else if (score >= 80) {
      scoreColor = const Color(0xFF0F7645);
    } else if (score >= 60) {
      scoreColor = const Color(0xFFB57008);
    } else {
      scoreColor = const Color(0xFFD32F2F);
    }

    final nextVisitLabel = _displayNextVisit;
    final isNotScheduled = nextVisitLabel == 'Not scheduled';

    return Row(
      children: [
        Expanded(
          child: Container(
            height: 100.h,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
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
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Health',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textGrey,
                  ),
                ),
                4.verticalSpace,
                Text(
                  score != null ? '$score' : '—',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w800,
                    color: scoreColor,
                  ),
                ),
              ],
            ),
          ),
        ),
        14.horizontalSpace,
        Expanded(
          child: Container(
            height: 100.h,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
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
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Next visit',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textGrey,
                  ),
                ),
                4.verticalSpace,
                Text(
                  nextVisitLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: isNotScheduled ? 15.5.sp : 24.sp,
                    fontWeight: isNotScheduled ? FontWeight.w700 : FontWeight.w800,
                    color: isNotScheduled
                        ? AppColors.textGrey
                        : const Color(0xFF0B223E),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuCard() {
    final openWo = _displayWorkOrdersCount;
    final itemsNeeded = _displayItemsNeededCount;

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
          _buildMenuRow(
            icon: SvgPicture.asset(
              AppAssets.icRepair,
              width: 20.w,
              height: 20.w,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryBlue,
                BlendMode.srcIn,
              ),
            ),
            iconBgColor: const Color(0xFFEDF4FE),
            title: 'Pool & equipment',
            onTap: () {
              final poolIdFromApi = _selectedPool?.id;
              final visitIdFromApi = _detailData?.nextVisit?.visitId ??
                  _detailData?.lastVisit?.visitId;
              final linked = GetIt.I
                  .get<StorageService>()
                  .todayRoutes
                  ?.data
                  ?.resolveLinkIds(
                    visitId: visitIdFromApi ?? widget.visitId,
                    poolId: poolIdFromApi ?? widget.poolId,
                    contractId: widget.contractId,
                    customerName: _displayName,
                  );
              Navigator.of(context).pushNamed(
                Routes.stopDetail,
                arguments: {
                  'visitId': visitIdFromApi ?? linked?.visitId ?? widget.visitId,
                  'poolId': poolIdFromApi ?? linked?.poolId ?? widget.poolId,
                  'customerName': _displayName,
                  'address': _displayAddress,
                  'initialTab': 1,
                },
              );
            },
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF0F3F6)),
          _buildMenuRow(
            icon: SvgPicture.asset(
              AppAssets.icClock,
              width: 20.w,
              height: 20.w,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryBlue,
                BlendMode.srcIn,
              ),
            ),
            iconBgColor: const Color(0xFFEDF4FE),
            title: 'Service history',
            onTap: () {
              Navigator.of(context).pushNamed(
                Routes.technicianServiceHistory,
                arguments: {
                  if ((_customerId ?? _detailData?.id)?.isNotEmpty ?? false)
                    'customerId': _customerId ?? _detailData?.id,
                  'customerName': _displayName,
                  if ((_selectedPool?.id ?? widget.poolId) != null)
                    'poolId': _selectedPool?.id ?? widget.poolId,
                  if (widget.contractId != null)
                    'contractId': widget.contractId,
                },
              );
            },
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF0F3F6)),
          _buildMenuRow(
            icon: SvgPicture.asset(
              AppAssets.icDocument,
              width: 20.w,
              height: 20.w,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryBlue,
                BlendMode.srcIn,
              ),
            ),
            iconBgColor: const Color(0xFFEDF4FE),
            title: 'Work orders',
            badgeText: openWo > 0 ? '$openWo' : null,
            badgeBgColor: const Color(0xFFE2EDFE),
            badgeTextColor: AppColors.primaryBlue,
            onTap: () {
              Navigator.of(context).pushNamed(Routes.workOrders).then((_) {
                if (mounted) _fetchCustomerDetail();
              });
            },
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF0F3F6)),
          _buildMenuRow(
            icon: SvgPicture.asset(
              AppAssets.icShoppingList,
              width: 20.w,
              height: 20.w,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryBlue,
                BlendMode.srcIn,
              ),
            ),
            iconBgColor: const Color(0xFFEDF4FE),
            title: 'Items / shopping',
            badgeText: itemsNeeded > 0 ? '$itemsNeeded' : null,
            badgeBgColor: const Color(0xFFFFF1D6),
            badgeTextColor: const Color(0xFFC07000),
            onTap: () {
              final poolIdFromApi = _selectedPool?.id;
              final visitIdFromApi = _detailData?.nextVisit?.visitId ??
                  _detailData?.lastVisit?.visitId;
              final linked = GetIt.I
                  .get<StorageService>()
                  .todayRoutes
                  ?.data
                  ?.resolveLinkIds(
                    visitId: visitIdFromApi ?? widget.visitId,
                    poolId: poolIdFromApi ?? widget.poolId,
                    contractId: widget.contractId,
                    customerName: _displayName,
                  );
              final stopId = linked?.stopId;
              final visitId =
                  visitIdFromApi ?? linked?.visitId ?? widget.visitId;
              Navigator.of(context)
                  .pushNamed(
                    Routes.shoppingList,
                    arguments: {
                      if (stopId != null) 'stopId': stopId,
                      if (visitId != null && visitId.trim().isNotEmpty)
                        'visitId': visitId.trim(),
                      'customerName': _displayName,
                    },
                  )
                  .then((_) {
                if (mounted) _fetchCustomerDetail();
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMenuRow({
    required Widget icon,
    required Color iconBgColor,
    required String title,
    String? badgeText,
    Color? badgeBgColor,
    Color? badgeTextColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: iconBgColor,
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
                  fontSize: 14.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkNavy,
                ),
              ),
            ),
            if (badgeText != null) ...[
              Container(
                constraints: BoxConstraints(minWidth: 22.w, minHeight: 22.w),
                padding: EdgeInsets.symmetric(horizontal: 6.w),
                decoration: BoxDecoration(
                  color: badgeBgColor ?? const Color(0xFFE2EDFE),
                  borderRadius: BorderRadius.circular(11.r),
                ),
                child: Center(
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: badgeTextColor ?? AppColors.primaryBlue,
                    ),
                  ),
                ),
              ),
              10.horizontalSpace,
            ],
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

  Widget _buildCallTextButton() {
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
          onTap: _onCallTextCustomerPressed,
          borderRadius: BorderRadius.circular(26.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                AppAssets.icPhone,
                width: 18.w,
                height: 18.w,
                colorFilter: const ColorFilter.mode(
                  Colors.black,
                  BlendMode.srcIn,
                ),
              ),
              10.horizontalSpace,
              Text(
                'Call / Text Customer',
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
