import 'package:flutter_skeleton/domain/model/customer_model/payment_methods_model.dart';

import '../../../../core/error/result.dart';
import '../../../repo/customer_billing_repo/customer_billing_repo.dart';
class AddPaymentMethodUseCase {
  final CustomerBillingRepo repository;

  AddPaymentMethodUseCase(this.repository);

  Future<Result<PaymentMethodsModel>> call({
    required String paymentMethodToken,
    bool isDefault = false,
    required String idempotencyKey,
  }) {
    return repository.addPaymentMethod(
      paymentMethodToken: paymentMethodToken,
      isDefault: isDefault,
      idempotencyKey: idempotencyKey,
    );
  }
}