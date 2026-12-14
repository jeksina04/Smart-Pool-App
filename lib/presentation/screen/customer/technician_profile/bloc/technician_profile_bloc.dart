import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/technician_profile/bloc/technician_profile_state.dart';

import '../../../../../domain/model/customer_model/technician_profile_model.dart';
import '../../../../../domain/use_case/customer/company/get_technician_profile_use_case.dart';
import '../../../login/bloc/login_state.dart';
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

/*class TechnicianProfileBloc extends Bloc<TechnicianProfileEvent, UiState> {
  final GetTechnicianProfileUseCase _getTechnicianProfileUseCase;

  TechnicianProfileBloc(this._getTechnicianProfileUseCase) : super(const IdleState()) {
    on<FetchTechnicianProfileEvent>((event, emit) async {
      emit(const LoadingState());

      final result = await _getTechnicianProfileUseCase(id: event.id);

      result.fold(
        onFailure: (failure) => emit(ErrorState(failure.message)),
        onSuccess: (data) => emit(SuccessState<TechnicianProfileResModel>(data)),
      );
    });
  }
}*/