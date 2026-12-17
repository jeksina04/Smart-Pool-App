import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';

class WorkTypeLoadResult {
  final List<String> workTypes;
  final String? errorMessage;

  const WorkTypeLoadResult({
    this.workTypes = const [],
    this.errorMessage,
  });
}

/// Bottom sheet picker displaying `workTypes` from GET /api/mob/technician/work-orders?tab=open.
class WorkTypePickerBottomSheet extends StatefulWidget {
  final List<String> initialWorkTypes;
  final bool hasLoadedOnce;
  final String? selectedWorkType;
  final Future<WorkTypeLoadResult>? pendingLoad;
  final Future<WorkTypeLoadResult> Function() onLoadWorkTypes;

  const WorkTypePickerBottomSheet({
    super.key,
    this.initialWorkTypes = const [],
    this.hasLoadedOnce = false,
    this.selectedWorkType,
    this.pendingLoad,
    required this.onLoadWorkTypes,
  });

  static Future<String?> show(
    BuildContext context, {
    List<String> initialWorkTypes = const [],
    bool hasLoadedOnce = false,
    String? selectedWorkType,
    Future<WorkTypeLoadResult>? pendingLoad,
    required Future<WorkTypeLoadResult> Function() onLoadWorkTypes,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => WorkTypePickerBottomSheet(
        initialWorkTypes: initialWorkTypes,
        hasLoadedOnce: hasLoadedOnce,
        selectedWorkType: selectedWorkType,
        pendingLoad: pendingLoad,
        onLoadWorkTypes: onLoadWorkTypes,
      ),
    );
  }

  @override
  State<WorkTypePickerBottomSheet> createState() =>
      _WorkTypePickerBottomSheetState();
}

class _WorkTypePickerBottomSheetState extends State<WorkTypePickerBottomSheet> {
  late List<String> _workTypes;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _workTypes = widget.initialWorkTypes;
    if (widget.pendingLoad != null) {
      _awaitLoad(widget.pendingLoad!);
    } else if (!widget.hasLoadedOnce) {
      _loadWorkTypes();
    }
  }

  Future<void> _loadWorkTypes() => _awaitLoad(widget.onLoadWorkTypes());

  Future<void> _awaitLoad(Future<WorkTypeLoadResult> future) async {
    if (_workTypes.isEmpty) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    final result = await future;
    if (!mounted) return;
    setState(() {
      if (result.workTypes.isNotEmpty) {
        _workTypes = result.workTypes;
      }
      _errorMessage = result.errorMessage;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: 0.65.sh),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
                    'Select type of work',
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
            const Divider(height: 1, thickness: 1, color: Color(0xFFEFF2F6)),
            Flexible(
              child: _buildBody(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _workTypes.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 40.h),
        child: const Center(
          child: CircularProgressIndicator(color: AppColors.primaryBlue),
        ),
      );
    }

    if (_errorMessage != null && _workTypes.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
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
              onPressed: _loadWorkTypes,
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
      );
    }

    if (_workTypes.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 36.h),
        child: Center(
          child: Text(
            'No work types available',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.5.sp,
              color: AppColors.textGrey,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 12.h),
      itemCount: _workTypes.length,
      separatorBuilder: (_, __) => const Divider(
        height: 1,
        thickness: 1,
        color: Color(0xFFF0F3F6),
      ),
      itemBuilder: (_, index) {
        final option = _workTypes[index];
        final isSelected = option == widget.selectedWorkType;
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            option,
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
          onTap: () => Navigator.of(context).pop(option),
        );
      },
    );
  }
}
