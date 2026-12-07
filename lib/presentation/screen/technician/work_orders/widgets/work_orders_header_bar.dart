import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';

/// Top header bar for Work Orders with hamburger menu, screen title, and add button (+)
class WorkOrdersHeaderBar extends StatelessWidget {
  final VoidCallback onMenuTap;
  final VoidCallback? onBack;
  final VoidCallback? onAddTap;
  final String title;
  final bool showAddButton;

  const WorkOrdersHeaderBar({
    super.key,
    required this.onMenuTap,
    this.onBack,
    this.onAddTap,
    this.title = 'Work orders',
    this.showAddButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          /// Leading button: Back button if onBack != null, else hamburger menu
          InkWell(
            onTap: onBack ?? onMenuTap,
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
                  onBack != null
                      ? Icons.arrow_back_ios_new_rounded
                      : Icons.menu_rounded,
                  size: onBack != null ? 18.w : 22.w,
                  color: AppColors.darkNavy,
                ),
              ),
            ),
          ),

          /// Title
          Text(
            title,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.darkNavy,
            ),
          ),

          /// Plus (+) button (hidden when canCreate is false)
          if (showAddButton)
            InkWell(
              onTap: onAddTap,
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
            )
          else
            SizedBox(width: 40.w),
        ],
      ),
    );
  }
}
