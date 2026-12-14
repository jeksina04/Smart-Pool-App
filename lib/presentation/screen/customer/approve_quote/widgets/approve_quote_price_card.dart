import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../domain/model/customer_model/quote_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class ApproveQuotePriceCard extends StatelessWidget {
  final QuoteModel quote;
  const ApproveQuotePriceCard({super.key, required this.quote});

  @override
  Widget build(BuildContext context) {
    final lineItems = quote.lineItems;
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 8,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Column(
            children: List.generate(lineItems.length, (index) {
              final item = lineItems[index];
              final isLast = index == lineItems.length - 1;

              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(20.w),
                    child: Row(
                      children: [
                        Text(
                          item.description ?? context.getString('service_default_label'),
                          style: AppTypography.sectionHeader,
                        ),
                        const Spacer(),
                        Text(
                          item.formattedAmount,
                          style: AppTypography.infoLabel,
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    const Divider(
                      height: 1,
                      color: AppColors.dividerColor,
                    ),
                ],
              );
            }),
          ),
        ),

        if (quote.isRecurring) ...[
          16.verticalSpace,
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.recurringQuoteBg,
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
                    Text(
                      'Recurring Service',
                      style: AppTypography.quoteDetailValue,
                    ),
                    Text(
                      quote.formattedTotal,
                      style: AppTypography.quickActionsHeading,
                    ),
                  ],
                ),
                4.verticalSpace,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.getString('recurring_over_months', {'months': '12'}),
                      style: AppTypography.infoLabel,
                    ),
                    Text(
                      "\$${((quote.totalInCents * 52) / 100.0).toStringAsFixed(2)}",
                      style: AppTypography.quoteDetailInfo,
                    ),
                  ],
                ),
                8.verticalSpace,
                Text(
                  'Billed monthly. You can pause or cancel with ${quote.terms?.cancellationNoticeDays ?? 30} days notice.',
                  style: AppTypography.disclaimerText.copyWith(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ]
      ],
    );
  }
}