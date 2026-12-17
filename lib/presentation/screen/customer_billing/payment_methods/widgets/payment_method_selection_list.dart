import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class PaymentMethodSelectionList extends StatelessWidget {
  final List paymentMethods;
  final String? selectedId;
  final ValueChanged<String> onSelected;
  final VoidCallback onConfirm;

  const PaymentMethodSelectionList({
    super.key,
    required this.paymentMethods,
    required this.selectedId,
    required this.onSelected,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    if (paymentMethods.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: Text('No saved payment methods available.')),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        children: [
          16.verticalSpace,
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(color: AppColors.cardShadow, blurRadius: 8.r, offset: const Offset(0, 2)),
              ],
            ),
            child: Column(
              children: [
                for (int i = 0; i < paymentMethods.length; i++) ...[
                  Builder(
                    builder: (context) {
                      final method = paymentMethods[i];
                      final methodId = method.id;
                      final brand = method.brand?.toUpperCase() ?? 'CARD';
                      final last4 = method.last4 ?? '----';
                      final cardTitle = '$brand •••• $last4';
                      final expMonth = method.expMonth;
                      final expYear = method.expYear;
                      final expiryStr = (expMonth != null && expYear != null)
                          ? 'Expires ${expMonth.toString().padLeft(2, '0')}/$expYear'
                          : '';
                      final defaultLabel = method.isDefault ? 'Default card' : 'Saved card';
                      final subtitle = expiryStr.isNotEmpty ? '$defaultLabel · $expiryStr' : defaultLabel;

                      return RadioListTile<String>(
                        value: methodId ?? '',
                        groupValue: selectedId,
                        activeColor: AppColors.primaryBlue,
                        onChanged: methodId == null ? null : (val) => onSelected(val!),
                        title: Text(cardTitle, style: AppTypography.sectionHeader),
                        subtitle: Text(subtitle, style: AppTypography.cardTitle),
                        secondary: method.isDefault
                            ? const Icon(Icons.check_circle_outline, color: AppColors.primaryBlue)
                            : null,
                      );
                    },
                  ),
                  if (i != paymentMethods.length - 1)
                    const Divider(height: 1, color: AppColors.dividerColor),
                ],
              ],
            ),
          ),
          20.verticalSpace,
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: paymentMethods.any((m) => m.id == selectedId) ? onConfirm : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.white,
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
              child: const Text('Use this payment method'),
            ),
          ),
        ],
      ),
    );
  }
}