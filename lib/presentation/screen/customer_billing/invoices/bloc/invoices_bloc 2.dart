import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../domain/use_case/customer/profile/get_customer_invoices_use_case.dart';
import 'invoices_event.dart';
import 'invoices_state.dart';

class InvoicesBloc extends Bloc<InvoicesEvent, InvoicesState> {
  final GetCustomerInvoicesUseCase _getCustomerInvoicesUseCase;

  InvoicesBloc(this._getCustomerInvoicesUseCase) : super(const InvoicesInitialState()) {
    on<FetchInvoicesEvent>(_onFetchInvoices);
  }

  Future<void> _onFetchInvoices(
      FetchInvoicesEvent event,
      Emitter<InvoicesState> emit,
      ) async {
    emit(const InvoicesLoadingState());

    final result = await _getCustomerInvoicesUseCase();

    result.fold(
      onFailure: (failure) => emit(InvoicesErrorState(failure.message)),
      onSuccess: (response) {
        if (response.data != null) {
          emit(InvoicesLoadedState(response.data!));
        } else {
          emit(const InvoicesErrorState('Failed to parse invoices data.'));
        }
      },
    );
  }
}