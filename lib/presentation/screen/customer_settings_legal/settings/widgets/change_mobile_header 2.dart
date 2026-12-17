import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../../util/app_assets.dart';
import '../../../../../../util/app_colors.dart';
import '../../../../../../util/app_typography.dart';

class ChangeMobileHeader extends StatelessWidget {
  const ChangeMobileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 36.w,
                height: 36.w,
                padding: EdgeInsets.all(10.w),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2)),
                  ],
                ),
                child: SvgPicture.asset(AppAssets.icBack),
              ),
            ),
          ),
          Text('Change mobile', style: AppTypography.sectionHeader),
        ],
      ),
    );
  }
}