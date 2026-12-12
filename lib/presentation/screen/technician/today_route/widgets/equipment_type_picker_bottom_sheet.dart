import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/domain/model/technician_pool_equipment_model.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';

class EquipmentTypeLoadResult {
  final List<EquipmentTypeOptionModel> equipmentTypes;
  final String? errorMessage;

  const EquipmentTypeLoadResult({
    this.equipmentTypes = const [],
    this.errorMessage,
  });
}

/// Bottom sheet picker displaying `equipmentTypes` from
/// `GET /api/mob/technician/pools/{id}/equipment`.
class EquipmentTypePickerBottomSheet extends StatefulWidget {
  final List<EquipmentTypeOptionModel> initialEquipmentTypes;
  final bool hasLoadedOnce;
  final EquipmentTypeOptionModel? selectedEquipmentType;
  final Future<EquipmentTypeLoadResult>? pendingLoad;
  final Future<EquipmentTypeLoadResult> Function()? onLoadEquipmentTypes;

  const EquipmentTypePickerBottomSheet({
    super.key,
    this.initialEquipmentTypes = const [],
    this.hasLoadedOnce = false,
    this.selectedEquipmentType,
    this.pendingLoad,
    this.onLoadEquipmentTypes,
  });

  static Future<EquipmentTypeOptionModel?> show(
    BuildContext context, {
    List<EquipmentTypeOptionModel> initialEquipmentTypes = const [],
    bool hasLoadedOnce = false,
    EquipmentTypeOptionModel? selectedEquipmentType,
    Future<EquipmentTypeLoadResult>? pendingLoad,
    Future<EquipmentTypeLoadResult> Function()? onLoadEquipmentTypes,
  }) {
    return showModalBottomSheet<EquipmentTypeOptionModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EquipmentTypePickerBottomSheet(
        initialEquipmentTypes: initialEquipmentTypes,
        hasLoadedOnce: hasLoadedOnce,
        selectedEquipmentType: selectedEquipmentType,
        pendingLoad: pendingLoad,
        onLoadEquipmentTypes: onLoadEquipmentTypes,
      ),
    );
  }

  @override
  State<EquipmentTypePickerBottomSheet> createState() =>
      _EquipmentTypePickerBottomSheetState();
}

class _EquipmentTypePickerBottomSheetState
    extends State<EquipmentTypePickerBottomSheet> {
  late List<EquipmentTypeOptionModel> _equipmentTypes;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _equipmentTypes = widget.initialEquipmentTypes;
    if (widget.pendingLoad != null) {
      _awaitLoad(widget.pendingLoad!);
    } else if (!widget.hasLoadedOnce && widget.onLoadEquipmentTypes != null) {
      _loadEquipmentTypes();
    }
  }

  Future<void> _loadEquipmentTypes() {
    final loader = widget.onLoadEquipmentTypes;
    if (loader == null) {
      return Future.value();
    }
    return _awaitLoad(loader());
  }

  Future<void> _awaitLoad(Future<EquipmentTypeLoadResult> future) async {
    if (_equipmentTypes.isEmpty) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    final result = await future;
    if (!mounted) return;
    setState(() {
      if (result.equipmentTypes.isNotEmpty) {
        _equipmentTypes = result.equipmentTypes;
      }
      _errorMessage = result.errorMessage;
      _isLoading = false;
    });
  }

  bool _isSelected(EquipmentTypeOptionModel option) {
    final selected = widget.selectedEquipmentType;
    if (selected == null) return false;
    final selectedKey = selected.key?.trim().toLowerCase() ?? '';
    final optionKey = option.key?.trim().toLowerCase() ?? '';
    if (selectedKey.isNotEmpty && optionKey.isNotEmpty) {
      return selectedKey == optionKey;
    }
    return selected.displayLabel.toLowerCase() ==
        option.displayLabel.toLowerCase();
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
                    'Select Equipment Type',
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
    if (_isLoading && _equipmentTypes.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 40.h),
        child: const Center(
          child: CircularProgressIndicator(color: AppColors.primaryBlue),
        ),
      );
    }

    if (_errorMessage != null && _equipmentTypes.isEmpty) {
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
            if (widget.onLoadEquipmentTypes != null) ...[
              12.verticalSpace,
              ElevatedButton(
                onPressed: _loadEquipmentTypes,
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
          ],
        ),
      );
    }

    if (_equipmentTypes.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 36.h),
        child: Center(
          child: Text(
            'No equipment types available',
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
      itemCount: _equipmentTypes.length,
      separatorBuilder: (_, __) => const Divider(
        height: 1,
        thickness: 1,
        color: Color(0xFFF0F3F6),
      ),
      itemBuilder: (_, index) {
        final option = _equipmentTypes[index];
        final isSelected = _isSelected(option);
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            option.displayLabel,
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
