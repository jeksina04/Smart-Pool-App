import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../domain/model/customer_model/invoice_detail_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class InvoiceDetailSummaryCard extends StatelessWidget {
  final InvoiceDetailInfo? info;

  const InvoiceDetailSummaryCard({super.key, this.info});

  @override
  Widget build(BuildContext context) {
    final statusText = (info?.isPaid ?? false) ? 'PAID' : (info?.status?.toUpperCase() ?? 'DUE');
    final isPaid = info?.isPaid ?? false;

    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          )
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Image.asset(AppAssets.spLogoOnboarding, width: 20.w, height: 20.w),
                  8.horizontalSpace,
                  Image.asset(AppAssets.woodmarkOnboarding, width: 76.w, height: 9.13.w)
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: isPaid ? AppColors.phStatusBg : AppColors.dueBadgeBg,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  statusText,
                  style: isPaid ? AppTypography.badgeText : AppTypography.notificationAlert,
                ),
              ),
            ],
          ),
          8.verticalSpace,
          Divider(color: AppColors.dividerColor, height: 1, indent: 1, endIndent: 1,),
          8.verticalSpace,
          _buildRow(context.getString('billed_to'), info?.billedTo ?? 'Customer'),
          8.verticalSpace,
          _buildRow(context.getString('issued'), info?.formattedIssueDate ?? ''),
          8.verticalSpace,
          _buildRow(context.getString('due'), info?.formattedDueDate ?? ''),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.cardTitle),
        Text(value, style: AppTypography.skipButton),
      ],
    );
  }
}