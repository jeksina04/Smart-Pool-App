import '../../../../core/error/result.dart';
import '../../../model/customer_model/pay_invoice_model.dart';
import '../../../repo/customer_billing_repo/customer_billing_repo.dart';

class GetPayAllQuoteUseCase {
  final CustomerBillingRepo _repository;
  GetPayAllQuoteUseCase(this._repository);

  Future<Result<PayAllQuoteResModel>> call({
    required String paymentMethodId,
    required String idempotencyKey,
  }) =>
      _repository.getPayAllQuote(
        paymentMethodId: paymentMethodId,
        idempotencyKey: idempotencyKey,
      );
}