import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../../domain/model/customer_model/quote_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class ApproveQuoteSummaryCard extends StatelessWidget {
  final QuoteModel quote;
  const ApproveQuoteSummaryCard({super.key, required this.quote});

  String _formatDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return 'N/A';
    try {
      final dt = DateTime.parse(rawDate);
      return DateFormat('d MMM yyyy').format(dt);
    } catch (_) {
      return rawDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    final qNumber = quote.quoteNumber ?? quote.id ?? '';
    final company = quote.quotedBy ?? '';
    final validDate = _formatDate(quote.validUntil);

    return Container(
      padding: EdgeInsets.all(20.w),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.getString('quote_number', {'id': qNumber}),
                style: AppTypography.quoteDetail,),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.statusHighBg,
                  borderRadius: BorderRadius.circular(12.r),),
                child: Text(
                  quote.status == 'sent' ? context.getString('status_awaiting') : (quote.status ?? context.getString('awaiting')),
                  style: AppTypography.awaitingText,),
              ),
            ],
          ),
          8.verticalSpace,
          Text(quote.title ?? '', style: AppTypography.userNameText),
          8.verticalSpace,
          const Divider(
            height: 1,
            color: AppColors.dividerColor,
            indent: 2,
            endIndent: 2,
          ),
          8.verticalSpace,
          _buildDetailRow(context.getString('quoted_by'), company),
          8.verticalSpace,
          _buildDetailRow(context.getString('valid_until'), validDate),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      children: [
        Text(label, style: AppTypography.quoteDetail),
        const Spacer(),
        Text(value, style: AppTypography.quoteDetailInfo),
      ],
    );
  }
}