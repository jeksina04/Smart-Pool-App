import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/domain/interactor/technician_customers_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_customers_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';

/// Bottom sheet picker that loads customers from GET /api/mob/technician/customers?status=all
/// and returns the selected [TechnicianCustomerListItem].
class CustomerPickerBottomSheet extends StatefulWidget {
  final List<TechnicianCustomerListItem> initialCustomers;
  final bool hasLoadedOnce;
  final TechnicianCustomerListItem? selectedCustomer;
  final ValueChanged<List<TechnicianCustomerListItem>> onCustomersLoaded;

  const CustomerPickerBottomSheet({
    super.key,
    this.initialCustomers = const [],
    this.hasLoadedOnce = false,
    this.selectedCustomer,
    required this.onCustomersLoaded,
  });

  static Future<TechnicianCustomerListItem?> show(
    BuildContext context, {
    List<TechnicianCustomerListItem> initialCustomers = const [],
    bool hasLoadedOnce = false,
    TechnicianCustomerListItem? selectedCustomer,
    required ValueChanged<List<TechnicianCustomerListItem>> onCustomersLoaded,
  }) {
    return showModalBottomSheet<TechnicianCustomerListItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CustomerPickerBottomSheet(
        initialCustomers: initialCustomers,
        hasLoadedOnce: hasLoadedOnce,
        selectedCustomer: selectedCustomer,
        onCustomersLoaded: onCustomersLoaded,
      ),
    );
  }

  @override
  State<CustomerPickerBottomSheet> createState() =>
      _CustomerPickerBottomSheetState();
}

class _CustomerPickerBottomSheetState extends State<CustomerPickerBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  late List<TechnicianCustomerListItem> _customers;
  bool _isLoading = false;
  String? _errorMessage;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _customers = widget.initialCustomers;
    if (!widget.hasLoadedOnce) {
      _fetchCustomers();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchCustomers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = GetIt.I.isRegistered<GetTechnicianCustomers>()
          ? await GetIt.I.get<GetTechnicianCustomers>()(status: 'all')
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .getCustomers(status: 'all');
      if (!mounted) return;

      final items = (res.data?.customers ?? const <TechnicianCustomerListItem>[])
          .where((c) =>
              (c.name?.trim().isNotEmpty ?? false) &&
              (c.resolvedCustomerId?.isNotEmpty ?? false))
          .toList()
        ..sort((a, b) => (a.name ?? '')
            .trim()
            .toLowerCase()
            .compareTo((b.name ?? '').trim().toLowerCase()));

      widget.onCustomersLoaded(items);
      setState(() {
        _customers = items;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = _extractErrorMessage(e);
      });
    }
  }

  String _extractErrorMessage(Object error) {
    if (error is ApiException) return error.message;
    if (error is HttpException) return error.message;
    if (error is SocketException) return 'Internet not connected';
    return 'Unable to load customers.';
  }

  List<TechnicianCustomerListItem> get _filteredCustomers {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _customers;
    return _customers.where((c) {
      final name = (c.name ?? '').toLowerCase();
      return name.contains(q);
    }).toList();
  }

  bool _isSelected(TechnicianCustomerListItem item) {
    final selectedId = widget.selectedCustomer?.resolvedCustomerId;
    final itemId = item.resolvedCustomerId;
    if (selectedId != null && itemId != null) {
      return selectedId == itemId;
    }
    final selectedName = widget.selectedCustomer?.name?.trim().toLowerCase();
    final itemName = item.name?.trim().toLowerCase();
    return selectedName != null &&
        selectedName.isNotEmpty &&
        selectedName == itemName;
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final filtered = _filteredCustomers;

    return Container(
      height: 0.72.sh,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            10.verticalSpace,
            Container(
              width: 38.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFFDDE4EE),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            12.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Select customer',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkNavy,
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(18.r),
                    child: Padding(
                      padding: EdgeInsets.all(4.w),
                      child: Icon(
                        Icons.close_rounded,
                        size: 22.w,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            12.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Container(
                height: 44.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F6FA),
                  borderRadius: BorderRadius.circular(22.r),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _query = val),
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 13.5.sp,
                    color: AppColors.darkNavy,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search customer',
                    hintStyle: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 13.sp,
                      color: const Color(0xFF8A99AD),
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 20.w,
                      color: const Color(0xFF7A8A9E),
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18.w,
                              color: const Color(0xFF7A8A9E),
                            ),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 11.h),
                  ),
                ),
              ),
            ),
            12.verticalSpace,
            const Divider(height: 1, thickness: 1, color: Color(0xFFEFF2F6)),
            Expanded(
              child: _buildListBody(filtered),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListBody(List<TechnicianCustomerListItem> filtered) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryBlue),
      );
    }

    if (_errorMessage != null && _customers.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 13.5.sp,
                  color: AppColors.textGrey,
                ),
              ),
              12.verticalSpace,
              ElevatedButton(
                onPressed: _fetchCustomers,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                ),
                child: Text(
                  'Retry',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (filtered.isEmpty) {
      return Center(
        child: Text(
          _query.trim().isEmpty ? 'No customers available' : 'No matching customers',
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 13.5.sp,
            color: AppColors.textGrey,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
      itemCount: filtered.length,
      separatorBuilder: (_, __) => const Divider(
        height: 1,
        thickness: 1,
        color: Color(0xFFF0F3F6),
      ),
      itemBuilder: (_, index) {
        final customer = filtered[index];
        final isSelected = _isSelected(customer);

        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            customer.name?.trim() ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 14.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: AppColors.darkNavy,
            ),
          ),
          trailing: isSelected
              ? const Icon(
                  Icons.check_rounded,
                  color: AppColors.primaryBlue,
                )
              : null,
          onTap: () => Navigator.of(context).pop(customer),
        );
      },
    );
  }
}
