import 'package:flutter_skeleton/domain/model/customer_model/payment_methods_model.dart';

import '../../../../core/error/result.dart';
import '../../../repo/customer_billing_repo/customer_billing_repo.dart';

class GetPaymentMethodsUseCase {
  final CustomerBillingRepo repository;

  GetPaymentMethodsUseCase(this.repository);

  Future<Result<PaymentMethodsModel>> call() {
    return repository.getPaymentMethods();
  }
}