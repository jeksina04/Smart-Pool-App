import '../../../../../domain/model/customer_model/payment_methods_model.dart';

abstract class PaymentMethodState {
  const PaymentMethodState();
}

class PaymentMethodInitialState extends PaymentMethodState {
  const PaymentMethodInitialState();
}

class PaymentMethodLoadingState extends PaymentMethodState {
  const PaymentMethodLoadingState();
}

class PaymentMethodLoadedState extends PaymentMethodState {
  final List<PaymentMethodModel> paymentMethods;
  final bool autoPayEnabled;
  final bool offlinePaymentsOnly;
  final bool isUpdating;
  final String? message;

  const PaymentMethodLoadedState({
    this.paymentMethods = const [],
    this.autoPayEnabled = false,
    this.offlinePaymentsOnly = false,
    this.isUpdating = false,
    this.message,
  });

  PaymentMethodLoadedState copyWith({
    List<PaymentMethodModel>? paymentMethods,
    bool? autoPayEnabled,
    bool? offlinePaymentsOnly,
    bool? isUpdating,
    String? message,
  }) {
    return PaymentMethodLoadedState(
      paymentMethods: paymentMethods ?? this.paymentMethods,
      autoPayEnabled: autoPayEnabled ?? this.autoPayEnabled,
      offlinePaymentsOnly:
      offlinePaymentsOnly ?? this.offlinePaymentsOnly,
      isUpdating: isUpdating ?? this.isUpdating,
      message: message,
    );
  }
}

class PaymentMethodErrorState extends PaymentMethodState {
  final String message;

  const PaymentMethodErrorState(this.message);
}