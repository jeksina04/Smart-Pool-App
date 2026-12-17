import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../domain/use_case/customer_settings_legal/delete_account/delete_account_use_case.dart';
import '../../../../../util/uuid_util.dart';
import 'delete_account_event.dart';
import 'delete_account_state.dart';

class DeleteAccountBloc extends Bloc<DeleteAccountEvent, DeleteAccountState> {
  final DeleteAccountUseCase _deleteAccountUseCase;

  DeleteAccountBloc(this._deleteAccountUseCase)
      : super(const DeleteAccountInitialState()) {
    on<SubmitDeleteAccountEvent>(_onSubmitDeleteAccount);
  }

  Future<void> _onSubmitDeleteAccount(
      SubmitDeleteAccountEvent event,
      Emitter<DeleteAccountState> emit,
      ) async {
    emit(const DeleteAccountLoadingState());

    final key = UuidUtil.generateV4();

    final result = await _deleteAccountUseCase(idempotencyKey: key);

    result.fold(
      onFailure: (failure) => emit(DeleteAccountErrorState(failure.message)),
      onSuccess: (response) {
        if (response.data != null) {
          emit(DeleteAccountSuccessState(response.data!));
        } else {
          emit(const DeleteAccountErrorState('Failed to delete account.'));
        }
      },
    );
  }
}