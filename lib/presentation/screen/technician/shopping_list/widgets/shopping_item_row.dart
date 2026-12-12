import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/domain/model/technician_shopping_list_model.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';

/// A row item in the Items needed / shopping list card supporting both tap
/// on checkbox/row and horizontal swipe to toggle installed state.
class ShoppingItemRow extends StatelessWidget {
  final ShoppingListItemDto item;
  final ValueChanged<bool> onToggle;
  final bool isUpdating;

  const ShoppingItemRow({
    super.key,
    required this.item,
    required this.onToggle,
    this.isUpdating = false,
  });

  @override
  Widget build(BuildContext context) {
    final amountText = item.formattedAmount;
    final rowKey = ValueKey(item.id ?? '${item.name}_${item.quantity}');

    return Dismissible(
      key: rowKey,
      direction: isUpdating
          ? DismissDirection.none
          : DismissDirection.horizontal,
      confirmDismiss: (_) async {
        if (!isUpdating) {
          onToggle(!item.installed);
        }
        return false;
      },
      background: Container(
        color: item.installed
            ? const Color(0xFFF1F5F9)
            : const Color(0xFFE8FBF3),
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            Icon(
              item.installed ? Icons.undo_rounded : Icons.check_circle_rounded,
              size: 18.w,
              color: item.installed
                  ? AppColors.textGrey
                  : const Color(0xFF10B981),
            ),
            8.horizontalSpace,
            Text(
              item.installed ? 'Mark not installed' : 'Mark installed',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: item.installed
                    ? AppColors.textGrey
                    : const Color(0xFF059669),
              ),
            ),
          ],
        ),
      ),
      secondaryBackground: Container(
        color: item.installed
            ? const Color(0xFFF1F5F9)
            : const Color(0xFFE8FBF3),
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        alignment: Alignment.centerRight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              item.installed ? 'Mark not installed' : 'Mark installed',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: item.installed
                    ? AppColors.textGrey
                    : const Color(0xFF059669),
              ),
            ),
            8.horizontalSpace,
            Icon(
              item.installed ? Icons.undo_rounded : Icons.check_circle_rounded,
              size: 18.w,
              color: item.installed
                  ? AppColors.textGrey
                  : const Color(0xFF10B981),
            ),
          ],
        ),
      ),
      child: InkWell(
        onTap: isUpdating ? null : () => onToggle(!item.installed),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              /// Rounded custom Checkbox (or subtle spinner while updating)
              Container(
                width: 26.w,
                height: 26.w,
                decoration: BoxDecoration(
                  color: item.installed
                      ? const Color(0xFF10B981)
                      : AppColors.white,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: item.installed
                        ? const Color(0xFF10B981)
                        : const Color(0xFFCBD5E1),
                    width: 1.8,
                  ),
                ),
                child: isUpdating
                    ? Padding(
                        padding: EdgeInsets.all(5.w),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: item.installed
                              ? AppColors.white
                              : AppColors.primaryBlue,
                        ),
                      )
                    : (item.installed
                        ? Icon(
                            Icons.check_rounded,
                            size: 18.w,
                            color: AppColors.white,
                          )
                        : null),
              ),
              14.horizontalSpace,

              /// Item Title & Status Subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.displayTitle,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkNavy,
                      ),
                    ),
                    3.verticalSpace,
                    Text(
                      item.statusLabel,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: item.installed
                            ? const Color(0xFF059669)
                            : AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
              ),

              /// Formatted Price
              if (amountText.isNotEmpty) ...[
                10.horizontalSpace,
                Text(
                  amountText,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
