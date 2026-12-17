import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../domain/model/customer_model/customer_company_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../service/navigation.dart';
import 'company_list_item.dart';

class ContactSection extends StatelessWidget {
  final CompanyDetailModel? company;
  const ContactSection({super.key, this.company});

  @override
  Widget build(BuildContext context) {
    final phone = company?.phone;
    final officeHours = company?.officeHours;
    final email = company?.email;
    final address = company?.address;
    final licence = company?.licence;
    final licenceNo = licence?.number ?? company?.licenseNumber;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        children: [
          if (phone != null && phone.isNotEmpty)
            CompanyListItem(
              icon: AppAssets.icPhone,
              title: phone,
              subtitle: officeHours != null && officeHours.isNotEmpty
                  ? 'Office · $officeHours'
                  : null,
              onTap: () => _makeCall(phone),
            ),
          if (email != null && email.isNotEmpty)
            CompanyListItem(
              icon: AppAssets.icEmail,
              title: email,
              onTap: () => _sendEmail(email),
            ),
          if (address != null && address.isNotEmpty)
            CompanyListItem(
              icon: AppAssets.icLocation,
              title: address,
              showArrow: false,
            ),
          if (licenceNo != null && licenceNo.isNotEmpty)
            CompanyListItem(
              icon: AppAssets.icLicense,
              title: context.getString('licence_label', {'number': licenceNo}),
              subtitle: licence?.summary ?? context.getString('licence_subtitle'),
              isLast: true,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  Routes.licenceInsurance,
                  arguments: {
                    'licenceNumber': licenceNo,
                    'licenceType': licence?.type ?? '',
                    'companyName': company?.name ?? '',
                    'summary': licence?.summary,
                  },
                );
              },
            ),
        ],
      ),
    );
  }

  void _makeCall(String phone) async {
    final clean = phone.replaceAll(RegExp(r'[^\d+]'), '');
    final uri = Uri.parse('tel:$clean');
    try {
      await launchUrl(uri);
    } catch (_) {}
  }

  void _sendEmail(String email) async {
    final uri = Uri.parse('mailto:$email');
    try {
      await launchUrl(uri);
    } catch (_) {}
  }
}