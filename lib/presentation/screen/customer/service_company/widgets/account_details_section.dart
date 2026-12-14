
import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../domain/model/customer_model/customer_company_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../service/navigation.dart';
import 'company_list_item.dart';

class AccountDetailsSection extends StatelessWidget {
  final AccountDetailModel? account;
  final String companyName;

  const AccountDetailsSection({
    super.key,
    this.account,
    this.companyName = '',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(color: AppColors.cardShadow, blurRadius: 8),
        ],
      ),
      child: Column(
        children: [
          if (account?.planName?.isNotEmpty == true)
            CompanyListItem(
              icon: AppAssets.icStar,
              title: context.getString('plan'),
              trailingText: account!.planName!,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  Routes.dashboard,
                  arguments: {'index': 4},
                );
              },
            ),
          if (account?.serviceDay?.isNotEmpty == true)
            CompanyListItem(
              icon: AppAssets.icCalendar,
              title: context.getString('service_day'),
              trailingText: account!.serviceDay!,
              onTap: () {
                Navigator.pushNamed(context, Routes.scheduledVisits);
              },
            ),
          if (account?.customerReference?.isNotEmpty == true)
            CompanyListItem(
              icon: AppAssets.icUserId,
              title: context.getString('customer_reference'),
              trailingText: account!.customerReference!,
              showArrow: false,
            ),
          if (account?.serviceAgreement != null)
            CompanyListItem(
              icon: AppAssets.icLegalDocuments,
              title: context.getString('service_agreement'),
              subtitle: account!.serviceAgreement!.title ??
                  context.getString(
                    'service_agreement_subtitle',
                    {'company': companyName},
                  ),
              isLast: true,
              onTap: () {},
            ),
        ],
      ),
    );
  }
}