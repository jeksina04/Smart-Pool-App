import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/visit_detail/bloc/visit_detail_state.dart';

import '../../../../../domain/interactor/interactor.dart';
import '../../../../../domain/model/customer_model/visit_detail_model.dart';
import '../../../../../domain/use_case/customer/visits/get_visit_detail_use_case.dart';
import '../../../login/bloc/login_state.dart';
import 'visit_detail_event.dart';

class VisitDetailBloc extends Bloc<VisitDetailEvent, VisitDetailState> {
  final GetVisitDetailUseCase _getVisitDetailUseCase;

  VisitDetailBloc(this._getVisitDetailUseCase) : super(const VisitDetailInitialState()) {
    on<FetchVisitDetailEvent>((event, emit) async {
      emit(const VisitDetailLoadingState());

      final result = await _getVisitDetailUseCase(visitId: event.visitId);

      result.fold(
        onFailure: (failure) => emit(VisitDetailErrorState(failure.message)),
        onSuccess: (data) => emit(VisitDetailLoadedState(data)),
      );
    });
  }
}

/*class VisitDetailBloc extends Bloc<VisitDetailEvent, UiState> {
  final GetVisitDetailUseCase _getVisitDetailUseCase;

  VisitDetailBloc(this._getVisitDetailUseCase) : super(const IdleState()) {
    on<FetchVisitDetailEvent>((event, emit) async {
      emit(const LoadingState());
      final result = await _getVisitDetailUseCase(visitId: event.visitId);

      result.fold(
        onFailure: (failure) => emit(ErrorState(failure.message)),
        onSuccess: (data) => emit(SuccessState<VisitDetailResModel>(data)),
      );
    });
  }
}*/