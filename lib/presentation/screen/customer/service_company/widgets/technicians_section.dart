import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../domain/model/customer_model/customer_company_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import '../../../../service/navigation.dart';
import 'company_list_item.dart';

class TechniciansSection extends StatelessWidget {
  final List<TechnicianModel> technicians;
  final String companyName;

  const TechniciansSection({
    super.key,
    required this.technicians,
    this.companyName = '',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (technicians.isNotEmpty)
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: const [BoxShadow(color: AppColors.cardShadow, blurRadius: 8)],
            ),
            child: Column(
              children: technicians.asMap().entries.map((entry) {
                final index = entry.key;
                final technician = entry.value;

                return CompanyListItem(
                  icon: AppAssets.icNavProfile,
                  title: technician.name ?? '',
                  subtitle: technician.subtitleText,
                  isLast: index == technicians.length - 1,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      Routes.technicianProfile,
                      arguments: {
                        'membershipId': technician.membershipId,
                        'name': technician.name,
                        'role': technician.role,
                        'visitsCount': technician.visits?.toString() ?? '0',
                        'lastVisitDate': technician.lastVisitAt,
                        'note': technician.note,
                        'companyName': companyName,
                      },
                    );
                  },
                );
              }).toList(),
            ),
          ),
        16.verticalSpace,
        Container(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 8.w, 8.h),
          decoration: BoxDecoration(
            color: AppColors.infoBannerBg,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: SvgPicture.asset(
                  AppAssets.icLicense,
                  height: 12.w,
                  colorFilter: const ColorFilter.mode(
                    AppColors.infoBannerText,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              8.horizontalSpace,
              Expanded(
                child: Text(
                  context.getString('technician_employment_notice', {'company': companyName}),
                  style: AppTypography.stripText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}