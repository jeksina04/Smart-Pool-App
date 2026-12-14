import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../domain/interactor/interactor.dart';
import '../../../../../domain/model/customer_model/customer_history_model.dart';
import '../../../../../domain/use_case/customer/visits/get_customer_history_use_case.dart';
import '../../../login/bloc/login_state.dart';
import 'history_event.dart';
import 'history_state.dart';

class CustomerHistoryBloc extends Bloc<CustomerHistoryEvent, HistoryState> {
  final GetCustomerHistoryUseCase _getCustomerHistoryUseCase;

  CustomerHistoryBloc(this._getCustomerHistoryUseCase) : super(const HistoryInitialState()) {
    on<FetchCustomerHistoryEvent>((event, emit) async {
      emit(const HistoryLoadingState());

      final result = await _getCustomerHistoryUseCase(
        kind: event.kind,
        limit: event.limit,
      );

      result.fold(
        onFailure: (failure) => emit(HistoryErrorState(failure.message)),
        onSuccess: (data) => emit(HistoryLoadedState(data)),
      );
    });
  }
}

/*class CustomerHistoryBloc extends Bloc<CustomerHistoryEvent, UiState> {
  final GetCustomerHistoryUseCase _getCustomerHistoryUseCase;

  CustomerHistoryBloc(this._getCustomerHistoryUseCase) : super(const IdleState()) {
    on<FetchCustomerHistoryEvent>((event, emit) async {
      emit(const LoadingState());
      final result = await _getCustomerHistoryUseCase(
        kind: event.kind,
        limit: event.limit,
      );

      result.fold(
        onFailure: (failure) => emit(ErrorState(failure.message)),
        onSuccess: (data) => emit(SuccessState<CustomerHistoryResModel>(data)),
      );
    });
  }
}*/