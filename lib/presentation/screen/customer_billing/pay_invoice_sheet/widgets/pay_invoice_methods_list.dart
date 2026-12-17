import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../../../util/app_assets.dart';
import '../../../../../../util/app_colors.dart';
import '../../../../../../util/app_typography.dart';

class PayInvoiceMethodsList extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onChanged;

  final String? selectedPaymentMethodId;
  final VoidCallback onSelectSavedCard;

  const PayInvoiceMethodsList({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
    required this.selectedPaymentMethodId,
    required this.onSelectSavedCard,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildMethod(
            context: context,
            index: 0,
            asset: AppAssets.icCreditCard,
            title: selectedPaymentMethodId == null
                ? 'Select saved card'
                : 'Saved card selected',
            subtitle: selectedPaymentMethodId == null
                ? 'Choose a card to pay this invoice'
                : 'Payment method ID: $selectedPaymentMethodId',
            extraPrice: '+\$4.62',
            onTap: onSelectSavedCard,
          ),

          const Divider(
            height: 1,
            color: AppColors.dividerColor,
          ),

          _buildMethod(
            context: context,
            index: 1,
            asset: AppAssets.icTransfer,
            title: context.getString('bank_transfer_ach'),
            subtitle: context.getString(
              'cheapest_way_desc',
              {'fee': '1'},
            ),
            extraPrice: '+\$1.54',
          ),

          const Divider(
            height: 1,
            color: AppColors.dividerColor,
          ),

          _buildMethod(
            context: context,
            index: 2,
            asset: AppAssets.icAdd,
            title: context.getString('new_card'),
            subtitle: context.getString(
              'fee_added',
              {'fee': '2.99%'},
            ),
            extraPrice: null,
          ),
        ],
      ),
    );
  }

  Widget _buildMethod({
    required BuildContext context,
    required int index,
    required String asset,
    required String title,
    required String subtitle,
    required String? extraPrice,
    VoidCallback? onTap,
  }) {
    final isSelected = selectedIndex == index;

    return InkWell(
      onTap: onTap ?? () => onChanged(index),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: AppColors.recurringQuoteBg,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: SizedBox(
                height: 20.w,
                width: 20.w,
                child: SvgPicture.asset(
                  asset,
                  colorFilter: const ColorFilter.mode(
                    AppColors.primaryBlue,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),

            12.horizontalSpace,

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.sectionHeader,
                  ),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardTitle,
                  ),
                ],
              ),
            ),

            if (extraPrice != null) ...[
              Text(
                extraPrice,
                style: AppTypography.skipButton,
              ),
              8.horizontalSpace,
            ],

            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: isSelected
                  ? AppColors.primaryBlue
                  : AppColors.dividerColor,
            ),
          ],
        ),
      ),
    );
  }
}