import '../../../core/error/result.dart';
import '../../model/customer_model/customer_plan_model.dart';
import '../../model/customer_model/invoice_detail_model.dart';
import '../../model/customer_model/pay_invoice_model.dart';
import '../../model/customer_model/payment_methods_model.dart';

abstract class CustomerBillingRepo {
  Future<Result<PaymentMethodsModel>> getPaymentMethods();

  Future<Result<PaymentMethodsModel>> addPaymentMethod({
    required String paymentMethodToken,
    bool isDefault = false,
    required String idempotencyKey,
  });

  Future<Result<PaymentMethodsModel>> updatePaymentMethod({
    required String paymentMethodId,
    bool? isDefault,
    bool? autoPayEnabled,
    required String idempotencyKey,
  });

  Future<Result<PaymentMethodsModel>> removePaymentMethod({
    required String paymentMethodId,
    required String idempotencyKey,
  });

  Future<Result<InvoiceDetailResModel>> getInvoiceDetail({required String id});

  Future<Result<List<int>>> downloadInvoicePdf({required String id});

  Future<Result<InvoiceFeeQuoteResModel>> getInvoiceFeeQuote({
    required String invoiceId,
    required String paymentMethodId,
    required String idempotencyKey,
  });

  Future<Result<PayInvoiceResModel>> payInvoice({
    required String invoiceId,
    required String paymentMethodId,
    required int acceptedFeeInCents,
    required String idempotencyKey,
  });

  Future<Result<PayAllQuoteResModel>> getPayAllQuote({
    required String paymentMethodId,
    required String idempotencyKey,
  });

  Future<Result<PayAllResModel>> payAllInvoices({
    required String paymentMethodId,
    required int acceptedFeeInCents,
    required String idempotencyKey,
  });

  Future<Result<PlanChangeRequestResModel>> requestPlanChange({
    String? desiredPlanId,
    String? desiredFrequency,
    String? notes,
    required String idempotencyKey,
  });
}