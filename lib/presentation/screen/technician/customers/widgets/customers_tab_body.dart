import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/domain/interactor/technician_customers_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_customers_model.dart';
import 'package:flutter_skeleton/domain/model/technician_today_routes_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';

/// T22 · Customers tab body calling GET /api/mob/technician/customers
/// with ?status=all|active|inactive, ?search=, and ?onMyRoute=true.
class CustomersTabBody extends StatefulWidget {
  final VoidCallback onMenuTap;
  final bool isActive;
  final TechnicianTodayRoutesData? routesData;

  const CustomersTabBody({
    super.key,
    required this.onMenuTap,
    required this.isActive,
    this.routesData,
  });

  @override
  State<CustomersTabBody> createState() => _CustomersTabBodyState();
}

class _CustomersTabBodyState extends State<CustomersTabBody> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  int _statusFilter = 0; // 0: all, 1: active, 2: inactive
  bool _filterTagsSelected = false;
  bool _filterOnMyRoute = false;
  String _searchQuery = '';

  bool _isLoading = false;
  bool _hasLoadedOnce = false;
  String? _errorMessage;
  int _requestSequence = 0;

  TechnicianCustomersData? _customersData;

  String get _statusParam {
    switch (_statusFilter) {
      case 1:
        return 'active';
      case 2:
        return 'inactive';
      default:
        return 'all';
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.isActive) {
      _fetchCustomers(showFullLoader: true);
    }
  }

  @override
  void didUpdateWidget(covariant CustomersTabBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive && !_hasLoadedOnce) {
      _fetchCustomers(showFullLoader: true);
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<TechnicianCustomersResModel> _callGetCustomers({
    required String status,
    String? search,
    required bool onMyRoute,
  }) {
    if (GetIt.I.isRegistered<GetTechnicianCustomers>()) {
      return GetIt.I.get<GetTechnicianCustomers>()(
        status: status,
        search: search,
        onMyRoute: onMyRoute,
      );
    }
    return TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl()).getCustomers(
      status: status,
      search: search,
      onMyRoute: onMyRoute,
    );
  }

  Future<void> _fetchCustomers({bool showFullLoader = false}) async {
    final requestId = ++_requestSequence;
    if (showFullLoader || !_hasLoadedOnce) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final res = await _callGetCustomers(
        status: _statusParam,
        search: _searchQuery,
        onMyRoute: _filterOnMyRoute,
      );
      if (!mounted || requestId != _requestSequence) return;
      setState(() {
        _customersData = res.data ?? TechnicianCustomersData();
        _hasLoadedOnce = true;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted || requestId != _requestSequence) return;
      final message = _extractErrorMessage(e);
      setState(() {
        _isLoading = false;
        if (_customersData == null) {
          _errorMessage = message;
        }
      });
      if (_customersData != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(message),
              duration: const Duration(seconds: 2),
            ),
          );
      }
    }
  }

  String _extractErrorMessage(Object error) {
    if (error is ApiException) return error.message;
    if (error is HttpException) return error.message;
    if (error is SocketException) return 'Internet not connected';
    return 'Unable to load customers.';
  }

  void _onSearchChanged(String value) {
    _searchQuery = value;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      _fetchCustomers();
    });
    setState(() {});
  }

  void _onToggleOnMyRoute() {
    setState(() {
      _filterOnMyRoute = !_filterOnMyRoute;
    });
    _fetchCustomers(showFullLoader: true);
  }

  void _onSelectStatus(int index) {
    if (_statusFilter == index) return;
    setState(() {
      _statusFilter = index;
    });
    _fetchCustomers(showFullLoader: true);
  }

  void _openAddCustomer() {
    Navigator.of(context).pushNamed(Routes.addCustomer).then((_) {
      if (mounted) _fetchCustomers();
    });
  }

  void _openCustomerDetail(TechnicianCustomerListItem item) {
    final addressText = (item.address != null && item.address!.trim().isNotEmpty)
        ? item.address!.trim()
        : 'No address yet';
    final linked = widget.routesData?.resolveLinkIds(
      poolId: item.poolId,
      contractId: item.contractId,
      customerName: item.name,
    );

    Navigator.of(context).pushNamed(
      Routes.techCustomerDetail,
      arguments: <String, dynamic>{
        'customerId': item.resolvedCustomerId,
        'name': item.name ?? 'Customer',
        'address': addressText,
        'frequency': item.frequency ?? '',
        'healthScore': item.healthScore,
        'nextVisit': 'Mon',
        'workOrdersCount': 1,
        'shoppingItemsCount': 2,
        'visitId': linked?.visitId,
        'poolId': linked?.poolId ?? item.poolId,
        'contractId': item.contractId,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _customersData?.customers ?? const <TechnicianCustomerListItem>[];
    final totalCount = _customersData?.count ?? items.length;
    final noteText = _customersData?.note?.trim();

    return Column(
      children: [
        _buildHeaderBar(totalCount),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSearchBar(),
              14.verticalSpace,
              _buildFilterChips(),
              16.verticalSpace,
              _buildSegmentedFilter(),
              16.verticalSpace,
            ],
          ),
        ),
        Expanded(
          child: _isLoading
              ? const FullScreenLoader()
              : _errorMessage != null && _customersData == null
                  ? _buildErrorState()
                  : _buildCustomersListSection(items),
        ),
        if (noteText != null && noteText.isNotEmpty)
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 12.h),
            child: _buildNoteBanner(noteText),
          ),
      ],
    );
  }

  Widget _buildHeaderBar(int count) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: widget.onMenuTap,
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
          Text(
            'Customers ($count)',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 17.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.darkNavy,
            ),
          ),
          InkWell(
            onTap: _openAddCustomer,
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

  Widget _buildSearchBar() {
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
        controller: _searchController,
        onChanged: _onSearchChanged,
        onSubmitted: (_) {
          _searchDebounce?.cancel();
          _fetchCustomers();
        },
        textInputAction: TextInputAction.search,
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
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    _searchDebounce?.cancel();
                    setState(() => _searchQuery = '');
                    _fetchCustomers();
                  },
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18.w,
                    color: const Color(0xFF7A8A9E),
                  ),
                )
              : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Row(
      children: [
        InkWell(
          onTap: () {
            setState(() => _filterTagsSelected = !_filterTagsSelected);
          },
          borderRadius: BorderRadius.circular(18.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
            decoration: BoxDecoration(
              color: _filterTagsSelected
                  ? AppColors.primaryBlue
                  : const Color(0xFFE8F1FE),
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_offer_outlined,
                  size: 14.w,
                  color: _filterTagsSelected
                      ? AppColors.white
                      : AppColors.primaryBlue,
                ),
                6.horizontalSpace,
                Text(
                  'Tags',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: _filterTagsSelected
                        ? AppColors.white
                        : AppColors.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
        ),
        10.horizontalSpace,
        InkWell(
          onTap: _onToggleOnMyRoute,
          borderRadius: BorderRadius.circular(18.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
            decoration: BoxDecoration(
              color: _filterOnMyRoute
                  ? AppColors.primaryBlue
                  : const Color(0xFFF0F3F7),
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Text(
              'On my route',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: _filterOnMyRoute
                    ? AppColors.white
                    : const Color(0xFF5A6B82),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSegmentedFilter() {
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
    final isSelected = _statusFilter == index;
    return Expanded(
      child: InkWell(
        onTap: () => _onSelectStatus(index),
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

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _errorMessage ?? 'Unable to load customers.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 14.sp,
                color: const Color(0xFF64748B),
              ),
            ),
            16.verticalSpace,
            ElevatedButton(
              onPressed: () => _fetchCustomers(showFullLoader: true),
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

  Widget _buildCustomersListSection(List<TechnicianCustomerListItem> items) {
    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _fetchCustomers(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: 20.w,
                vertical: 32.h,
              ),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                'No customers found.',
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

    return RefreshIndicator(
      onRefresh: () => _fetchCustomers(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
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
            children: List.generate(items.length, (index) {
              final item = items[index];
              return Column(
                children: [
                  _buildCustomerCardRow(item),
                  if (index != items.length - 1)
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
    );
  }

  Widget _buildCustomerCardRow(TechnicianCustomerListItem item) {
    final int? score = item.healthScore;
    final bool isInactive = !item.active;
    final addressText =
        (item.address != null && item.address!.trim().isNotEmpty)
            ? item.address!.trim()
            : 'No address yet';
    final freqText = item.frequency?.trim() ?? '';
    final subtitleText =
        freqText.isNotEmpty ? '$addressText · $freqText' : addressText;

    return InkWell(
      onTap: () => _openCustomerDetail(item),
      borderRadius: BorderRadius.circular(16.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name ?? 'Customer',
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
                          subtitleText,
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
            if (score != null) ...[
              8.horizontalSpace,
              _buildHealthScorePill(score),
            ],
            8.horizontalSpace,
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

  Widget _buildHealthScorePill(int score) {
    final Color bg;
    final Color fg;
    if (score >= 80) {
      bg = const Color(0xFFE2F6EC);
      fg = const Color(0xFF0F7645);
    } else if (score >= 60) {
      bg = const Color(0xFFFEF3E2);
      fg = const Color(0xFFB57008);
    } else {
      bg = const Color(0xFFFFEBEE);
      fg = const Color(0xFFD32F2F);
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        '$score',
        style: TextStyle(
          fontFamily: AppTypography.poppinsFont,
          fontSize: 12.sp,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildNoteBanner(String note) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F1FE),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Text(
        note,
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
}
