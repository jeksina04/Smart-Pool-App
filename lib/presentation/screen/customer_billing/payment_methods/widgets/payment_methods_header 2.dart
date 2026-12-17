import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class PaymentMethodsHeader extends StatelessWidget {
  const PaymentMethodsHeader({super.key});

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
                decoration: const BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
                child: Center(child: SvgPicture.asset(AppAssets.icBack, width: 20.w)),
              ),
            ),
          ),
          Text(context.getString('payment_methods_title'), style: AppTypography.sectionHeader),
        ],
      ),
    );
  }
}