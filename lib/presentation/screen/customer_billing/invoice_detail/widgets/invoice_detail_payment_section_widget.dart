import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../domain/model/customer_model/invoice_detail_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import '../../../../service/navigation.dart';

class InvoiceDetailPaymentSection extends StatelessWidget {
  final Map<String, dynamic> invoice;
  final InvoicePaymentOptions? paymentOptions;

  const InvoiceDetailPaymentSection({
    super.key,
    required this.invoice,
    this.paymentOptions,
  });

  @override
  Widget build(BuildContext context) {
    final companyName = paymentOptions?.howToPay?.companyName ?? 'NSP Pool & Spa Services';
    final options = paymentOptions?.options ?? [];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.ifYouPayOnlineBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
            ),
            child: Row(
              children: [
                Text(
                  context.getString('if_you_pay_online'),
                  style: AppTypography.inputLabel,
                ),
                8.horizontalSpace,
                Expanded(
                  child: Text(
                    context.getString('fee_added_by', {'company': companyName}),
                    style: AppTypography.infoLabel,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.dividerColor),
          for (final opt in options) ...[
            _buildOptionRow(context, opt),
            const Divider(height: 1, color: AppColors.dividerColor),
          ],
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Text(
              context.getString('payment_fee_disclaimer', {'company': companyName}),
              style: AppTypography.infoLabel,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionRow(BuildContext context, InvoicePaymentOptionItem opt) {
    final isOffline = opt.method == 'offline';
    final icon = opt.method == 'ach'
        ? AppAssets.icTransfer
        : (opt.method == 'card' ? AppAssets.icCreditCard : AppAssets.icDocument);

    return Padding(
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
              height: 18.w,
              width: 18.w,
              child: SvgPicture.asset(
                icon,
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
                Text(opt.label ?? '', style: AppTypography.skipButton),
                RichText(
                  text: TextSpan(
                    style: AppTypography.infoLabel,
                    children: [
                      TextSpan(text: opt.formattedEstimatedFee),
                      if (isOffline)
                        TextSpan(
                          text: ' — ${context.getString('how_to_pay')}',
                          style: AppTypography.bottomTextHighlight,
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              Navigator.pushNamed(
                                context,
                                Routes.howToPay,
                                arguments: invoice,
                              );
                            },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Text(opt.formattedEstimatedTotal, style: AppTypography.skipButton),
        ],
      ),
    );
  }
}