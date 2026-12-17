import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/domain/model/location_lookup_model.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';

class StatePickerBottomSheet extends StatefulWidget {
  final List<StateItem> initialStates;
  final StateItem? selectedState;
  final Future<List<StateItem>> Function() onLoadStates;

  const StatePickerBottomSheet({
    super.key,
    required this.initialStates,
    required this.selectedState,
    required this.onLoadStates,
  });

  @override
  State<StatePickerBottomSheet> createState() => _StatePickerBottomSheetState();
}

class _StatePickerBottomSheetState extends State<StatePickerBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  late List<StateItem> _states;
  bool _isLoading = false;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _states = widget.initialStates;
    if (_states.isEmpty) {
      _loadStates();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadStates() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final fetched = await widget.onLoadStates();
      if (!mounted) return;
      setState(() {
        _states = fetched;
        _isLoading = false;
        if (fetched.isEmpty) {
          _error = 'No states available.';
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Unable to load states.';
      });
    }
  }

  List<StateItem> get _filteredStates {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _states;
    return _states.where((s) {
      final name = (s.name ?? '').toLowerCase();
      final code = (s.code ?? '').toLowerCase();
      return name.contains(q) || code.contains(q);
    }).toList();
  }

  bool _isSelected(StateItem item) {
    final sel = widget.selectedState;
    if (sel == null) return false;
    final c1 = item.code?.trim().toUpperCase();
    final c2 = sel.code?.trim().toUpperCase();
    if (c1 != null && c1.isNotEmpty && c1 == c2) return true;
    final n1 = item.name?.trim().toLowerCase();
    final n2 = sel.name?.trim().toLowerCase();
    return n1 != null && n1.isNotEmpty && n1 == n2;
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final filtered = _filteredStates;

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
                    'Select state',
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
                    hintText: 'Search state name or code',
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

  Widget _buildListBody(List<StateItem> filtered) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _states.isEmpty) {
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
                onPressed: _loadStates,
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
          'No matching states',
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
        final state = filtered[index];
        final isSelected = _isSelected(state);
        final name = (state.name?.trim().isNotEmpty ?? false)
            ? state.name!.trim()
            : (state.code ?? '');
        final code = state.code?.trim() ?? '';

        return ListTile(
          dense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 2.h),
          title: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 14.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? AppColors.primaryBlue : AppColors.darkNavy,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (code.isNotEmpty)
                Text(
                  code,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color:
                        isSelected ? AppColors.primaryBlue : AppColors.textGrey,
                  ),
                ),
              if (isSelected) ...[
                8.horizontalSpace,
                Icon(
                  Icons.check_rounded,
                  size: 18.w,
                  color: AppColors.primaryBlue,
                ),
              ],
            ],
          ),
          onTap: () => Navigator.of(context).pop(state),
        );
      },
    );
  }
}
