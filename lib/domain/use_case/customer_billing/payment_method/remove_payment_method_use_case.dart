import 'package:flutter_skeleton/domain/model/customer_model/payment_methods_model.dart';

import '../../../../core/error/result.dart';
import '../../../repo/customer_billing_repo/customer_billing_repo.dart';

class RemovePaymentMethodUseCase {
  final CustomerBillingRepo repository;

  RemovePaymentMethodUseCase(this.repository);

  Future<Result<PaymentMethodsModel>> call({
    required String paymentMethodId,
    required String idempotencyKey,
  }) {
    return repository.removePaymentMethod(
      paymentMethodId: paymentMethodId,
      idempotencyKey: idempotencyKey,
    );
  }
}