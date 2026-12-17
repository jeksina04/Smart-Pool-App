import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../domain/model/customer_model/customer_licence_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class InsuranceSectionCard extends StatelessWidget {
  final List<InsuranceDetailModel> insuranceList;

  const InsuranceSectionCard({
    super.key,
    required this.insuranceList,
  });

  @override
  Widget build(BuildContext context) {
    if (insuranceList.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.getString('insurance'),
          style: AppTypography.quickActionsHeading,
        ),
        8.verticalSpace,
        Container(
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
            children: List.generate(insuranceList.length, (index) {
              final item = insuranceList[index];
              final isLast = index == insuranceList.length - 1;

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
                      child: SvgPicture.asset(AppAssets.icLicense),
                    ),
                    title: Text(
                      item.kind ?? '',
                      style: AppTypography.sectionHeader,
                    ),
                    subtitle: Text(
                      item.subtitleText,
                      style: AppTypography.infoLabel,
                    ),
                  ),
                  if (!isLast)
                    const Divider(height: 1, color: AppColors.dividerColor),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}