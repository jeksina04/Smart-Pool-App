import '../../../../core/error/result.dart';
import '../../../model/customer_model/pay_invoice_model.dart';
import '../../../repo/customer_billing_repo/customer_billing_repo.dart';

class PayInvoiceUseCase {
  final CustomerBillingRepo _repository;
  PayInvoiceUseCase(this._repository);

  Future<Result<PayInvoiceResModel>> call({
    required String invoiceId,
    required String paymentMethodId,
    required int acceptedFeeInCents,
    required String idempotencyKey,
  }) =>
      _repository.payInvoice(
        invoiceId: invoiceId,
        paymentMethodId: paymentMethodId,
        acceptedFeeInCents: acceptedFeeInCents,
        idempotencyKey: idempotencyKey,
      );
}