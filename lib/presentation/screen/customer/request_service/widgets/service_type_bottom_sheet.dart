import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../domain/model/customer_model/service_request_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class ServiceTypeBottomSheet extends StatelessWidget {
  final List<ServiceTypeOption> options;
  final String selectedServiceType;
  final String? serviceTypeNote;
  final ValueChanged<ServiceTypeOption> onServiceTypeSelected;

  const ServiceTypeBottomSheet({
    super.key,
    required this.options,
    required this.selectedServiceType,
    this.serviceTypeNote,
    required this.onServiceTypeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24.r),
        ),
          boxShadow: [
            BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 40,
                offset: Offset(0, 16))
          ]),
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            8.verticalSpace,

            Container(
              width: 36.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.dividerColor,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            16.verticalSpace,

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(context.getString('service_type'), style: AppTypography.poolCareSupport),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 36.w,
                    height: 36.w,
                    padding: EdgeInsets.all(12.w),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2)),
                      ],
                    ),
                    child: SvgPicture.asset(AppAssets.icClose),
                  ),
                ),
              ],
            ),
            16.verticalSpace,
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2)),
                ],
              ),
              child: Column(
                children: [
                  for (int i = 0; i < options.length; i++)
                    _buildItem(
                      context,
                      options[i],
                      isLast: i == options.length - 1,
                    ),
                ],
              ),
            ),
            if (serviceTypeNote != null && serviceTypeNote!.isNotEmpty) ...[
              16.verticalSpace,
              Text(
                serviceTypeNote!,
                style: AppTypography.dividerText,
                textAlign: TextAlign.center,
              ),
            ],
            8.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _buildItem(BuildContext context, ServiceTypeOption option, {bool isLast = false}) {
    final String label = option.label ?? option.serviceType ?? '';
    final bool isSelected = label == selectedServiceType;

    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          title: Text(label, style: AppTypography.sectionHeader),
          trailing: isSelected ? SvgPicture.asset(AppAssets.icCheck) : null,
          onTap: () {
            onServiceTypeSelected(option);
          },
        ),
        if (!isLast) const Divider(height: 1, color: AppColors.dividerColor),
      ],
    );
  }
}