import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../domain/use_case/customer/add_ons/get_add_ons_use_case.dart';
import '../../../../../domain/use_case/customer/visits/get_scheduled_visits_use_case.dart';
import '../../../login/bloc/login_state.dart';
import 'services_event.dart';
import 'services_state.dart';

class ServicesBloc extends Bloc<ServicesEvent, ServicesState> {
  final GetAddOnsUseCase _getAddOnsUseCase;

  ServicesBloc(this._getAddOnsUseCase) : super(const ServicesInitialState()) {
    on<FetchServicesDataEvent>((event, emit) async {
      emit(const ServicesLoadingState());

      final result = await _getAddOnsUseCase();

      result.fold(
        onFailure: (failure) => emit(ServicesErrorState(failure.message)),
        onSuccess: (data) => emit(ServicesLoadedState(data)),
      );
    });
  }
}

/*class ServicesBloc extends Bloc<ServicesEvent, UiState> {
  final GetAddOnsUseCase _getAddOnsUseCase;
  final GetScheduledVisitsUseCase _getScheduledVisitsUseCase;

  ServicesBloc(
      this._getAddOnsUseCase,
      this._getScheduledVisitsUseCase,
      ) : super(const IdleState()) {
    on<FetchServicesDataEvent>((event, emit) async {
      emit(const LoadingState());

      final addOnsResult = await _getAddOnsUseCase();
      final visitsResult = await _getScheduledVisitsUseCase();

      if (addOnsResult.isFailure) {
        emit(ErrorState(addOnsResult.failureOrNull?.message ?? 'Failed to load services data.'));
        return;
      }
      if (visitsResult.isFailure) {
        emit(ErrorState(visitsResult.failureOrNull?.message ?? 'Failed to load scheduled visits.'));
        return;
      }

      emit(SuccessState<ServicesDataModel>(
        ServicesDataModel(
          addOnsData: addOnsResult.dataOrNull?.data,
          scheduledVisitsData: visitsResult.dataOrNull?.data,
        ),
      ));
    });
  }
}*/