import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../domain/model/customer_model/add_ons_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class QuoteHeaderCard extends StatelessWidget {
  final AddOnItemModel? addOn;

  const QuoteHeaderCard({super.key, this.addOn});

  @override
  Widget build(BuildContext context) {
    final title = addOn?.name ?? '';
    final duration = addOn?.durationLabel ?? '';
    final fromPriceCents = addOn?.fromPriceInCents ?? 25000;
    final priceStr = "from \$${(fromPriceCents / 100).toStringAsFixed(0)}";
    final summary = addOn?.summary ?? context.getString('quote_approval_disclaimer');

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: AppColors.infoBannerBg,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(AppAssets.icWaterDrop),
              ),
              12.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.userNameText),
                    2.verticalSpace,
                    Text(
                      "$duration · $priceStr",
                      style: AppTypography.cardTitle,
                    ),
                  ],
                ),
              ),
            ],
          ),
          12.verticalSpace,
          const Divider(color: AppColors.dividerColor, height: 1),
          12.verticalSpace,
          Text(
            summary,
            style: AppTypography.quoteDetail,
          ),
        ],
      ),
    );
  }
}