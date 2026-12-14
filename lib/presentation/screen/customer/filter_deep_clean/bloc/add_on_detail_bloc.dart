import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../domain/model/customer_model/add_ons_model.dart';
import '../../../../../domain/use_case/customer/add_ons/get_add_on_detail_use_case.dart';
import '../../../login/bloc/login_state.dart';
import 'add_on_detail_event.dart';
import 'add_on_detail_state.dart';

class AddOnDetailBloc extends Bloc<AddOnDetailEvent, AddOnDetailState> {
  final GetAddOnDetailUseCase _getAddOnDetailUseCase;

  AddOnDetailBloc(this._getAddOnDetailUseCase) : super(const AddOnDetailInitialState()) {
    on<FetchAddOnDetailEvent>((event, emit) async {
      emit(const AddOnDetailLoadingState());

      final result = await _getAddOnDetailUseCase(id: event.id);

      result.fold(
        onFailure: (failure) => emit(AddOnDetailErrorState(failure.message)),
        onSuccess: (data) => emit(AddOnDetailLoadedState(data)),
      );
    });
  }
}

/*class AddOnDetailBloc extends Bloc<AddOnDetailEvent, UiState> {
  final GetAddOnDetailUseCase _getAddOnDetailUseCase;

  AddOnDetailBloc(this._getAddOnDetailUseCase) : super(const IdleState()) {
    on<FetchAddOnDetailEvent>((event, emit) async {
      emit(const LoadingState());

      final result = await _getAddOnDetailUseCase(id: event.id);

      result.fold(
        onFailure: (failure) => emit(ErrorState(failure.message)),
        onSuccess: (data) => emit(SuccessState<AddOnDetailResModel>(data)),
      );
    });
  }
}*/