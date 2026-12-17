abstract class PayInvoiceEvent {
  const PayInvoiceEvent();
}

class FetchFeeQuoteEvent extends PayInvoiceEvent {
  final String invoiceId;
  final String paymentMethodId;
  final String idempotencyKey;

  const FetchFeeQuoteEvent({
    required this.invoiceId,
    required this.paymentMethodId,
    required this.idempotencyKey,
  });
}

class SubmitPayInvoiceEvent extends PayInvoiceEvent {
  final String invoiceId;
  final String paymentMethodId;
  final int acceptedFeeInCents;
  final String idempotencyKey;

  const SubmitPayInvoiceEvent({
    required this.invoiceId,
    required this.paymentMethodId,
    required this.acceptedFeeInCents,
    required this.idempotencyKey,
  });
}

class FetchPayAllQuoteEvent extends PayInvoiceEvent {
  final String paymentMethodId;
  final String idempotencyKey;

  const FetchPayAllQuoteEvent({
    required this.paymentMethodId,
    required this.idempotencyKey,
  });
}

class SubmitPayAllEvent extends PayInvoiceEvent {
  final String paymentMethodId;
  final int acceptedFeeInCents;
  final String idempotencyKey;

  const SubmitPayAllEvent({
    required this.paymentMethodId,
    required this.acceptedFeeInCents,
    required this.idempotencyKey,
  });
}