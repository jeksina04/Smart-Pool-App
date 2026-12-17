import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../domain/model/customer_model/add_ons_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import '../../../../service/navigation.dart';

class AddOnsSection extends StatelessWidget {
  final AddOnsData? addOnsData;

  const AddOnsSection({
    super.key,
    this.addOnsData,
  });

  @override
  Widget build(BuildContext context) {
    final addOns = addOnsData?.addOns ?? [];

    // Hide the section completely if add-ons list is empty
    if (addOns.isEmpty) {
      return const SizedBox.shrink();
    }

    final companyName = addOnsData?.companyName ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.getString(
              'add_ons_title', {'company': companyName}),
          style: AppTypography.quickActionsHeading,
        ),
        16.verticalSpace,
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 8,
                  offset: const Offset(0, 2))
            ],
          ),
          child: Column(
            children: List.generate(addOns.length, (index) {
              final item = addOns[index];
              return _buildAddOnItem(
                context,
                item: item,
                isLast: index == addOns.length - 1,
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildAddOnItem(
      BuildContext context, {
        required AddOnItemModel item,
        bool isLast = false,
      }) {
    // Select dynamic icon based on name
    String icon = AppAssets.icWrench;
    final lowerName = (item.name ?? '').toLowerCase();
    if (lowerName.contains('water') || lowerName.contains('green')) {
      icon = AppAssets.icWaterDrop;
    }

    // Build subtitle based on durationLabel and buyable flag
    String? subtitle;
    if (item.durationLabel != null && item.durationLabel!.isNotEmpty) {
      if (item.buyable) {
        subtitle = "${item.durationLabel} · ${context.getString('buy_in_app')}";
      } else {
        subtitle = "${item.durationLabel} · ${context.getString('quoted_after_photos')}";
      }
    } else if (!item.buyable || item.pricing == 'quote') {
      subtitle = context.getString('quoted_after_photos');
    }

    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          leading: Container(
            width: 40.w,
            height: 40.w,
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: AppColors.infoBannerBg,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: SvgPicture.asset(
              icon,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryBlue,
                BlendMode.srcIn,
              ),
            ),
          ),
          title: Text(item.name ?? '', style: AppTypography.sectionHeader),
          subtitle: subtitle != null
              ? Text(subtitle, style: AppTypography.infoLabel)
              : null,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(item.formattedPrice, style: AppTypography.priceText,),
              8.horizontalSpace,
              SvgPicture.asset(AppAssets.icChevronRight,),
            ],
          ),
          onTap: () {
            if (item.buyable) {
              if (lowerName.contains('equipment')) {
                Navigator.pushNamed(context, Routes.equipmentInspection, arguments: {'addOnId': item.id});
              } else {
                Navigator.pushNamed(context, Routes.addOnDetail, arguments: {'addOnId': item.id});
              }
            } else {
              Navigator.pushNamed(context, Routes.greenPoolRecovery, arguments: {'addOnId': item.id});
            }
          },
        ),
        if (!isLast)
          const Divider(
            height: 1,
            color: AppColors.dividerColor,
          ),
      ]
    );
  }
}