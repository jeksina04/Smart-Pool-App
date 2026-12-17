import '../../../../core/error/result.dart';
import '../../../model/customer_model/pay_invoice_model.dart';
import '../../../repo/customer_billing_repo/customer_billing_repo.dart';

class GetInvoiceFeeQuoteUseCase {
  final CustomerBillingRepo _repository;
  GetInvoiceFeeQuoteUseCase(this._repository);

  Future<Result<InvoiceFeeQuoteResModel>> call({
    required String invoiceId,
    required String paymentMethodId,
    required String idempotencyKey,
  }) =>
      _repository.getInvoiceFeeQuote(
        invoiceId: invoiceId,
        paymentMethodId: paymentMethodId,
        idempotencyKey: idempotencyKey,
      );
}