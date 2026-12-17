import '../../../../../domain/model/customer_model/delete_account_model.dart';

abstract class DeleteAccountState {
  const DeleteAccountState();
}

class DeleteAccountInitialState extends DeleteAccountState {
  const DeleteAccountInitialState();
}

class DeleteAccountLoadingState extends DeleteAccountState {
  const DeleteAccountLoadingState();
}

class DeleteAccountSuccessState extends DeleteAccountState {
  final DeleteAccountData data;
  const DeleteAccountSuccessState(this.data);
}

class DeleteAccountErrorState extends DeleteAccountState {
  final String message;
  const DeleteAccountErrorState(this.message);
}