import '../../../../../domain/model/customer_model/add_ons_model.dart';

sealed class AddOnDetailState {
  const AddOnDetailState();
}

class AddOnDetailInitialState extends AddOnDetailState {
  const AddOnDetailInitialState();
}

class AddOnDetailLoadingState extends AddOnDetailState {
  const AddOnDetailLoadingState();
}

class AddOnDetailLoadedState extends AddOnDetailState {
  final AddOnDetailResModel response;
  const AddOnDetailLoadedState(this.response);
}

class AddOnDetailErrorState extends AddOnDetailState {
  final String message;
  const AddOnDetailErrorState(this.message);
}