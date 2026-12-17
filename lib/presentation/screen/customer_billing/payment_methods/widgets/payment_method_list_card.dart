import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../domain/model/customer_model/payment_methods_model.dart';
import '../../../../../util/app_colors.dart';
import 'payment_method_tile.dart';

class PaymentMethodListCard extends StatelessWidget {
  final List<PaymentMethodModel> methods;

  final ValueChanged<PaymentMethodModel> onMakeDefault;
  final ValueChanged<PaymentMethodModel> onRemove;

  const PaymentMethodListCard({
    super.key,
    required this.methods,
    required this.onMakeDefault,
    required this.onRemove,
  });

  String _getDisplayName(PaymentMethodModel method) {
    final brand = method.brand?.toUpperCase() ?? 'CARD';
    final last4 = method.last4 ?? '----';

    return '$brand •••• $last4';
  }

  String _getExpiry(PaymentMethodModel method) {
    final month = method.expMonth;
    final year = method.expYear;

    if (month == null || year == null) {
      return 'Expiry unavailable';
    }

    return '${month.toString().padLeft(2, '0')}/$year';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: methods.isEmpty
          ? Padding(
        padding: EdgeInsets.all(24.w),
        child: const Center(
          child: Text('No saved cards'),
        ),
      )
          : Column(
        children: [
          for (int i = 0; i < methods.length; i++) ...[
            PaymentMethodTile(
              title: _getDisplayName(methods[i]),
              subtitle: 'Expires ${_getExpiry(methods[i])}',
              isDefault: methods[i].isDefault,
              onTap: () {
                if (!methods[i].isDefault) {
                  onMakeDefault(methods[i]);
                }
              },
              onRemove: () => onRemove(methods[i]),
            ),
            if (i != methods.length - 1)
              const Divider(
                height: 1,
                color: AppColors.cardBorder,
              ),
          ],
        ],
      ),
    );
  }
}