import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';

/// Bottom sheet picker displaying cities for the selected country/state with search.
class CityPickerBottomSheet extends StatefulWidget {
  final List<String> initialCities;
  final String? selectedCity;
  final Future<List<String>> Function({String? query}) onLoadCities;

  const CityPickerBottomSheet({
    super.key,
    required this.initialCities,
    required this.selectedCity,
    required this.onLoadCities,
  });

  @override
  State<CityPickerBottomSheet> createState() => _CityPickerBottomSheetState();
}

class _CityPickerBottomSheetState extends State<CityPickerBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  late List<String> _baseCities;
  late List<String> _cities;
  Timer? _searchDebounce;
  int _reqSeq = 0;
  bool _isLoading = false;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _baseCities = widget.initialCities;
    _cities = widget.initialCities;
    if (_cities.isEmpty) {
      _loadCities();
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCities({String? query}) async {
    final trimmedQuery = query?.trim();
    final isInitialQuery = trimmedQuery == null || trimmedQuery.isEmpty;
    final seq = ++_reqSeq;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final fetched = await widget.onLoadCities(
        query: isInitialQuery ? null : trimmedQuery,
      );
      if (!mounted || seq != _reqSeq) return;
      setState(() {
        if (isInitialQuery) {
          _baseCities = fetched;
        }
        _cities = fetched;
        _isLoading = false;
        if (fetched.isEmpty && isInitialQuery) {
          _error = 'No cities available.';
        }
      });
    } catch (e) {
      if (!mounted || seq != _reqSeq) return;
      var msg = 'Unable to load cities.';
      if (e is ApiException &&
          e.message.trim().isNotEmpty &&
          e.message != 'Something went wrong') {
        msg = e.message.trim();
      } else if (e is SocketException) {
        msg = 'Internet not connected';
      }
      setState(() {
        _isLoading = false;
        _error = msg;
      });
    }
  }

  void _onSearchChanged(String val) {
    _searchDebounce?.cancel();
    final trimmed = val.trim();
    setState(() {
      _query = val;
      if (trimmed.isEmpty) {
        _error = null;
        if (_baseCities.isNotEmpty) {
          ++_reqSeq;
          _cities = _baseCities;
          _isLoading = false;
        }
      }
    });

    if (trimmed.isEmpty) {
      if (_baseCities.isEmpty) {
        _loadCities();
      }
      return;
    }

    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _loadCities(query: trimmed);
    });
  }

  List<String> get _filteredCities {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _cities;
    return _cities.where((c) => c.toLowerCase().contains(q)).toList();
  }

  bool _isSelected(String city) {
    final sel = widget.selectedCity?.trim().toLowerCase();
    if (sel == null || sel.isEmpty) return false;
    return city.trim().toLowerCase() == sel;
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final filtered = _filteredCities;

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
                    'Select city',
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
                  onChanged: _onSearchChanged,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 13.5.sp,
                    color: AppColors.darkNavy,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search city',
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
                              _onSearchChanged('');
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

  Widget _buildListBody(List<String> filtered) {
    if (_isLoading && filtered.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 13.5.sp,
                  color: AppColors.textGrey,
                ),
              ),
              12.verticalSpace,
              ElevatedButton(
                onPressed: () => _loadCities(
                  query: _query.trim().isEmpty ? null : _query.trim(),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (filtered.isEmpty) {
      return Center(
        child: Text(
          'No matching cities',
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 13.5.sp,
            color: AppColors.textGrey,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      itemCount: filtered.length,
      separatorBuilder: (_, __) => const Divider(
        height: 1,
        thickness: 1,
        indent: 20,
        endIndent: 20,
        color: Color(0xFFF3F6FA),
      ),
      itemBuilder: (context, index) {
        final city = filtered[index];
        final isSelected = _isSelected(city);

        return ListTile(
          dense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 2.h),
          title: Text(
            city,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 14.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? AppColors.primaryBlue : AppColors.darkNavy,
            ),
          ),
          trailing: isSelected
              ? Icon(
                  Icons.check_rounded,
                  size: 18.w,
                  color: AppColors.primaryBlue,
                )
              : null,
          onTap: () => Navigator.of(context).pop(city),
        );
      },
    );
  }
}
