import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../domain/model/customer_model/help_and_support_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class CompanyContactCard extends StatelessWidget {
  final HelpCompanyContactModel contact;

  const CompanyContactCard({
    super.key,
    required this.contact,
  });

  Widget _detail(String label, String? value) {
    if (value == null || value.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(top: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.infoLabel),
          SizedBox(height: 3.h),
          Text(value, style: AppTypography.quoteDetailInfo),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            contact.companyName ?? 'Service Company',
            style: AppTypography.quickActionsHeading,
          ),
          _detail('Phone', contact.phone),
          _detail('Email', contact.email),
          _detail('Address', contact.address),
          _detail('License Number', contact.licenseNumber),
        ],
      ),
    );
  }
}