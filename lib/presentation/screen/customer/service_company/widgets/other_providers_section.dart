import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../../domain/model/customer_model/customer_company_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import '../../../../service/navigation.dart';
import 'company_list_item.dart';

class OtherProvidersSection extends StatelessWidget {
  final List<CompanyDetailModel> endedCompanies;
  final bool showSwitchCompany;

  const OtherProvidersSection({
    super.key,
    required this.endedCompanies,
    this.showSwitchCompany = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: const [BoxShadow(color: AppColors.cardShadow, blurRadius: 8)],
          ),
          child: Column(
            children: [
              if (showSwitchCompany)
                CompanyListItem(
                  icon: AppAssets.icSwitch,
                  title: context.getString('switch_company'),
                  subtitle: context.getString('switch_company_subtitle'),
                  isLast: endedCompanies.isEmpty,
                  onTap: () {
                    Navigator.pushNamed(context, Routes.switchCompany);
                  },
                ),
              ...endedCompanies.asMap().entries.map((entry) {
                final index = entry.key;
                final company = entry.value;
                final since = _formatYear(company.customerSince);
                final ended = _formatYear(company.endedAt);
                final range = (since.isNotEmpty && ended.isNotEmpty)
                    ? '$since – $ended'
                    : (since.isNotEmpty ? 'Since $since' : 'Previous');

                return CompanyListItem(
                  icon: AppAssets.icNavHistory,
                  title: company.name ?? context.getString(('previous_provider')),
                  subtitle: 'Previous · $range · ${company.visitsCount ?? 0} visits',
                  isLast: index == endedCompanies.length - 1,
                  onTap: () {
                    Navigator.pushNamed(context, Routes.dashboard, arguments: {'index': 2});
                  },
                );
              }),
            ],
          ),
        ),
        16.verticalSpace,
        Container(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 8.w, 8.h),
          decoration: BoxDecoration(
            color: AppColors.providersStripBg,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: SvgPicture.asset(
                  AppAssets.icLock,
                  height: 8.w,
                  colorFilter: ColorFilter.mode(
                      AppColors.statusHighText, BlendMode.srcIn),
                ),
              ),
              8.horizontalSpace,
              Expanded(
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: context.getString('visit_history_before_not'),
                        style: AppTypography.stripText.copyWith(color: AppColors.statusHighText),
                      ),
                      TextSpan(
                        text: ' ${context.getString('visit_history_not')} ',
                        style: AppTypography.statusText,
                      ),
                      TextSpan(
                        text: context.getString('visit_history_after_not'),
                        style: AppTypography.stripText.copyWith(color: AppColors.statusHighText),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatYear(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    try {
      final dt = DateTime.parse(raw).toLocal();
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return raw;
    }
  }
}