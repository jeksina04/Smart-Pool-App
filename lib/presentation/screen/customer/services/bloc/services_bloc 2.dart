import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../domain/use_case/customer/add_ons/get_add_ons_use_case.dart';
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
