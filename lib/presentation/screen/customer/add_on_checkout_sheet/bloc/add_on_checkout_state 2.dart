import '../../../../../domain/model/customer_model/add_on_checkout_model.dart';

sealed class AddOnCheckoutState {
  const AddOnCheckoutState();
}

class AddOnCheckoutInitialState extends AddOnCheckoutState {
  const AddOnCheckoutInitialState();
}

class AddOnCheckoutLoadingState extends AddOnCheckoutState {
  const AddOnCheckoutLoadingState();
}

class AddOnQuoteLoadedState extends AddOnCheckoutState {
  final AddOnQuoteResModel response;
  const AddOnQuoteLoadedState(this.response);
}

class AddOnOrderSuccessState extends AddOnCheckoutState {
  final AddOnOrderResModel response;
  const AddOnOrderSuccessState(this.response);
}

class AddOnFeeChangedState extends AddOnCheckoutState {
  final String message;
  final AddOnQuoteData? newQuote;
  const AddOnFeeChangedState(this.message, {this.newQuote});
}

class AddOnRateLimitedState extends AddOnCheckoutState {
  final int retryAfterSeconds;
  final String message;
  const AddOnRateLimitedState({required this.retryAfterSeconds, required this.message});
}

class AddOnCheckoutErrorState extends AddOnCheckoutState {
  final String message;
  const AddOnCheckoutErrorState(this.message);
}