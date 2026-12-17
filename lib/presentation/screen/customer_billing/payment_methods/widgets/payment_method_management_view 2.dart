import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../util/app_typography.dart';
import '../bloc/payment_methods_state.dart';
import 'payment_method_list_card.dart';
import 'auto_pay_card.dart';
import 'add_card_button.dart';

class PaymentMethodManagementView extends StatelessWidget {
  final PaymentMethodLoadedState state;
  final VoidCallback onAddCard;
  final ValueChanged onMakeDefault;
  final ValueChanged onRemove;
  final ValueChanged<bool> onAutoPayChanged;

  const PaymentMethodManagementView({
    super.key,
    required this.state,
    required this.onAddCard,
    required this.onMakeDefault,
    required this.onRemove,
    required this.onAutoPayChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        children: [
          16.verticalSpace,
          PaymentMethodListCard(
            methods: state.paymentMethods,
            onMakeDefault: onMakeDefault,
            onRemove: onRemove,
          ),
          16.verticalSpace,
          AutoPayCard(
            isEnabled: state.autoPayEnabled,
            hasDefaultMethod: state.paymentMethods.any((method) => method.isDefault),
            onChanged: onAutoPayChanged,
          ),
          16.verticalSpace,
          if (!state.offlinePaymentsOnly)
            AddCardButton(onPressed: onAddCard),
          if (state.offlinePaymentsOnly)
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Text('This company accepts offline payments only.', style: AppTypography.cardTitle),
            ),
          16.verticalSpace,
        ],
      ),
    );
  }
}