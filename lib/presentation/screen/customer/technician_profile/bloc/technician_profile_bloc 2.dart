import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/technician_profile/bloc/technician_profile_state.dart';

import '../../../../../domain/use_case/customer/company/get_technician_profile_use_case.dart';
import 'technician_profile_event.dart';

class TechnicianProfileBloc extends Bloc<TechnicianProfileEvent, TechnicianProfileState> {
  final GetTechnicianProfileUseCase _getTechnicianProfileUseCase;

  TechnicianProfileBloc(this._getTechnicianProfileUseCase) : super(const TechnicianProfileInitialState()) {
    on<FetchTechnicianProfileEvent>((event, emit) async {
      emit(const TechnicianProfileLoadingState());

      final result = await _getTechnicianProfileUseCase(id: event.id);

      result.fold(
        onFailure: (failure) => emit(TechnicianProfileErrorState(failure.message)),
        onSuccess: (data) => emit(TechnicianProfileLoadedState(data)),
      );
    });
  }
}