import '../../../../../domain/model/customer_model/add_on_checkout_model.dart';
import '../../../../../domain/model/customer_model/add_ons_model.dart';

sealed class GreenPoolRecoveryState {
  const GreenPoolRecoveryState();
}

class GreenPoolRecoveryInitialState extends GreenPoolRecoveryState {
  const GreenPoolRecoveryInitialState();
}

class GreenPoolRecoveryLoadingState extends GreenPoolRecoveryState {
  const GreenPoolRecoveryLoadingState();
}

class QuotedAddOnDetailLoadedState extends GreenPoolRecoveryState {
  final AddOnDetailResModel response;
  const QuotedAddOnDetailLoadedState(this.response);
}

class PhotoUploadSuccessState extends GreenPoolRecoveryState {
  final String storageKey;
  final List<int> bytes;

  const PhotoUploadSuccessState({
    required this.storageKey,
    required this.bytes,
  });
}

class QuotedAddOnOrderSuccessState extends GreenPoolRecoveryState {
  final AddOnOrderResModel response;
  const QuotedAddOnOrderSuccessState(this.response);
}

class GreenPoolRecoveryErrorState extends GreenPoolRecoveryState {
  final String message;
  const GreenPoolRecoveryErrorState(this.message);
}