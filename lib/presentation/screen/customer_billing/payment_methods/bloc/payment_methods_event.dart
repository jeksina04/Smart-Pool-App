abstract class PaymentMethodEvent {
  const PaymentMethodEvent();
}

class FetchPaymentMethodsEvent extends PaymentMethodEvent {
  const FetchPaymentMethodsEvent();
}

class AddPaymentMethodEvent extends PaymentMethodEvent {
  final String paymentMethodToken;
  final bool isDefault;
  final String idempotencyKey;

  const AddPaymentMethodEvent({
    required this.paymentMethodToken,
    required this.idempotencyKey,
    this.isDefault = false,
  });
}

class UpdatePaymentMethodEvent extends PaymentMethodEvent {
  final String paymentMethodId;
  final bool? isDefault;
  final bool? autoPayEnabled;
  final String idempotencyKey;

  const UpdatePaymentMethodEvent({
    required this.paymentMethodId,
    required this.idempotencyKey,
    this.isDefault,
    this.autoPayEnabled,
  });
}

class RemovePaymentMethodEvent extends PaymentMethodEvent {
  final String paymentMethodId;
  final String idempotencyKey;

  const RemovePaymentMethodEvent({
    required this.paymentMethodId,
    required this.idempotencyKey,
  });
}