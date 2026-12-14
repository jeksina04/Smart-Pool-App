import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/service_paused/bloc/service_status_state.dart';

import '../../../../../domain/model/customer_model/service_status_model.dart';
import '../../../../../domain/use_case/customer/company/get_service_status_use_case.dart';
import '../../../login/bloc/login_state.dart';
import 'service_status_event.dart';

class ServiceStatusBloc extends Bloc<ServiceStatusEvent, ServiceStatusState> {
  final GetServiceStatusUseCase _getServiceStatusUseCase;

  ServiceStatusBloc(this._getServiceStatusUseCase) : super(const ServiceStatusInitialState()) {
    on<FetchServiceStatusEvent>((event, emit) async {
      emit(const ServiceStatusLoadingState());

      final result = await _getServiceStatusUseCase();

      result.fold(
        onFailure: (failure) => emit(ServiceStatusErrorState(failure.message)),
        onSuccess: (data) => emit(ServiceStatusLoadedState(data)),
      );
    });
  }
}

/*class ServiceStatusBloc extends Bloc<ServiceStatusEvent, UiState> {
  final GetServiceStatusUseCase _getServiceStatusUseCase;

  ServiceStatusBloc(this._getServiceStatusUseCase) : super(const IdleState()) {
    on<FetchServiceStatusEvent>((event, emit) async {
      emit(const LoadingState());

      final result = await _getServiceStatusUseCase();

      result.fold(
        onFailure: (failure) => emit(ErrorState(failure.message)),
        onSuccess: (data) => emit(SuccessState<ServiceStatusResModel>(data)),
      );
    });
  }
}*/