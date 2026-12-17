import '../../../../core/error/result.dart';
import '../../../model/customer_model/pay_invoice_model.dart';
import '../../../repo/customer_billing_repo/customer_billing_repo.dart';

class PayAllInvoicesUseCase {
  final CustomerBillingRepo _repository;
  PayAllInvoicesUseCase(this._repository);

  Future<Result<PayAllResModel>> call({
    required String paymentMethodId,
    required int acceptedFeeInCents,
    required String idempotencyKey,
  }) =>
      _repository.payAllInvoices(
        paymentMethodId: paymentMethodId,
        acceptedFeeInCents: acceptedFeeInCents,
        idempotencyKey: idempotencyKey,
      );
}