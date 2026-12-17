import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../domain/model/customer_model/add_on_checkout_model.dart';
import '../../../../../../util/app_colors.dart';
import '../../../../../../util/app_typography.dart';

class CheckoutPriceBreakdown extends StatelessWidget {
  final AddOnQuoteData? quoteData;
  final String fallbackTitle;
  final double fallbackBasePrice;

  const CheckoutPriceBreakdown({
    super.key,
    this.quoteData,
    this.fallbackTitle = 'Filter deep clean',
    this.fallbackBasePrice = 120.00,
  });

  @override
  Widget build(BuildContext context) {
    final title = quoteData?.addOn?.name ?? fallbackTitle;
    final subtotal = quoteData != null
        ? quoteData!.subtotalAmount
        : fallbackBasePrice;
    final taxRate = quoteData?.taxRate ?? 8.25;
    final taxAmount = quoteData != null
        ? quoteData!.taxAmount
        : (subtotal * (taxRate / 100.0));
    final totalAmount = quoteData != null
        ? quoteData!.totalAmount
        : (subtotal + taxAmount);

    final feeAmount = quoteData != null ? quoteData!.feeAmount : (totalAmount * 0.0299);
    final feeRateStr = quoteData != null && quoteData!.feeRateBps > 0
        ? '${(quoteData!.feeRateBps / 100.0).toStringAsFixed(2)}%'
        : '2.99%';

    final chargedAmount = quoteData != null
        ? quoteData!.chargedAmount
        : (totalAmount + feeAmount);

    final discountInCents = quoteData?.discountInCents ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Service and tax card
        Container(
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
            children: [
              _buildRow(
                title,
                '\$${subtotal.toStringAsFixed(2)}',
              ),
              if (discountInCents > 0) ...[
                const Divider(
                  height: 1,
                  color: AppColors.dividerColor,
                ),
                _buildRow(
                  'Discount',
                  '-\$${(discountInCents / 100.0).toStringAsFixed(2)}',
                ),
              ],
              const Divider(
                height: 1,
                color: AppColors.dividerColor,
              ),
              _buildRow(
                context.getString(
                  'sales_tax',
                  {'tax': '${taxRate.toStringAsFixed(2)}%'},
                ),
                '\$${taxAmount.toStringAsFixed(2)}',
              ),
            ],
          ),
        ),

        16.verticalSpace,

        _buildSummaryRow(
          context.getString('total_label'),
          '\$${totalAmount.toStringAsFixed(2)}',
          isBold: true,
        ),

        if (feeAmount > 0) ...[
          16.verticalSpace,
          _buildSummaryRow(
            context.getString('card_fee', {'fee': feeRateStr}),
            '\$${feeAmount.toStringAsFixed(2)}',
            isGrey: true,
          ),
        ],

        Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: const Divider(
            height: 1,
            color: AppColors.dividerColor,
          ),
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.getString('charged_to_your_card'),
              style: AppTypography.tabTextUnselected,
            ),
            Text(
              '\$${chargedAmount.toStringAsFixed(2)}',
              style: AppTypography.quickActionsHeading,
            ),
          ],
        )
      ],
    );
  }

  Widget _buildRow(String label, String value) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(
        horizontal: 16.w,
        vertical: 4.h,
      ),
      title: Text(label, style: AppTypography.sectionHeader),
      trailing: Text(
        value,
        style: AppTypography.infoLabel,
      ),
    );
  }

  Widget _buildSummaryRow(
      String label,
      String value, {
        bool isBold = false,
        bool isGrey = false,
      }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            label,
            style: isGrey ? AppTypography.infoLabel : AppTypography.sectionHeader,
          ),
        ),
        8.verticalSpace,
        Text(
          value,
          style: isBold
              ? AppTypography.poolCareSupport
              : AppTypography.quoteDetailInfo,
        ),
      ],
    );
  }
}