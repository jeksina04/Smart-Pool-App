
abstract class AddOnCheckoutEvent {
  const AddOnCheckoutEvent();
}

class FetchAddOnQuoteEvent extends AddOnCheckoutEvent {
  final String addOnId;
  final String? paymentMethodId;

  const FetchAddOnQuoteEvent({
    required this.addOnId,
    this.paymentMethodId,
  });
}

class SubmitAddOnOrderEvent extends AddOnCheckoutEvent {
  final String addOnId;
  final String? paymentMethodId;
  final int acceptedFeeInCents;
  final String? preferredDate;

  const SubmitAddOnOrderEvent({
    required this.addOnId,
    this.paymentMethodId,
    required this.acceptedFeeInCents,
    this.preferredDate,
  });
}
