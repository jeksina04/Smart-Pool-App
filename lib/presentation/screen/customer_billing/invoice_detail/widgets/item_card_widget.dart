import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../domain/model/customer_model/invoice_detail_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class InvoiceDetailItemsCard extends StatelessWidget {
  final List<InvoiceLineItemDetail> lines;
  final InvoiceDetailInfo? info;

  const InvoiceDetailItemsCard({
    super.key,
    required this.lines,
    this.info,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
          for (int i = 0; i < lines.length; i++) ...[
            _buildItem(
              lines[i].description ?? 'Service item',
              null,
              lines[i].formattedAmount,
            ),
            if (i != lines.length - 1 || (info?.taxInCents ?? 0) > 0)
              const Divider(height: 1, color: AppColors.dividerColor),
          ],
          if ((info?.taxInCents ?? 0) > 0) ...[
            _buildItem("Sales tax", null, info!.formattedTax),
          ],
          const Divider(height: 1, color: AppColors.dividerColor),
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.invoiceDetailTotalBg,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(16.r)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(context.getString('total_label'), style: AppTypography.nextButton),
                Text(info?.formattedTotal ?? '\$0.00', style: AppTypography.quickActionsHeading),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(String title, String? subtitle, String price) {
    final isSalesTax = title.startsWith("Sales tax");
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: isSalesTax ? AppTypography.inputHint : AppTypography.sectionHeader,
                ),
                if (subtitle != null) ...[
                  4.verticalSpace,
                  Text(
                    subtitle,
                    style: AppTypography.infoLabel,
                  ),
                ],
              ],
            ),
          ),
          16.horizontalSpace,
          Text(
            price,
            style: isSalesTax ? AppTypography.inputText : AppTypography.poolHealthScore,
          ),
        ],
      ),
    );
  }
}