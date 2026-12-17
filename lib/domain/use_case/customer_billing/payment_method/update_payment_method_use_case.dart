import 'package:flutter_skeleton/domain/model/customer_model/payment_methods_model.dart';

import '../../../../core/error/result.dart';
import '../../../repo/customer_billing_repo/customer_billing_repo.dart';

class UpdatePaymentMethodUseCase {
  final CustomerBillingRepo repository;

  UpdatePaymentMethodUseCase(this.repository);

  Future<Result<PaymentMethodsModel>> call({
    required String paymentMethodId,
    bool? isDefault,
    bool? autoPayEnabled,
    required String idempotencyKey,
  }) {
    return repository.updatePaymentMethod(
      paymentMethodId: paymentMethodId,
      isDefault: isDefault,
      autoPayEnabled: autoPayEnabled,
      idempotencyKey: idempotencyKey,
    );
  }
}