import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/water_test/bloc/water_test_state.dart';
import '../../../../../domain/model/customer_model/water_test_history_model.dart';
import '../../../../../domain/use_case/customer/pool_health/get_water_test_history_use_case.dart';
import '../../../../base/base_widget.dart';
import '../../../login/bloc/login_state.dart';
import 'water_test_event.dart';

class WaterTestBloc extends Bloc<WaterTestEvent, WaterTestState> {
  final GetWaterTestHistoryUseCase _getWaterTestHistoryUseCase;

  WaterTestBloc(this._getWaterTestHistoryUseCase) : super(const WaterTestInitialState()) {
    on<FetchWaterTestHistoryEvent>((event, emit) async {
      emit(const WaterTestLoadingState());

      final result = await _getWaterTestHistoryUseCase(weeks: event.weeks);

      result.fold(
        onFailure: (failure) => emit(WaterTestErrorState(failure.message)),
        onSuccess: (data) => emit(WaterTestLoadedState(data)),
      );
    });
  }
}

/*class WaterTestBloc extends Bloc<WaterTestEvent, UiState> {
  final GetWaterTestHistoryUseCase _getWaterTestHistoryUseCase;

  WaterTestBloc(this._getWaterTestHistoryUseCase) : super(const IdleState()) {
    on<FetchWaterTestHistoryEvent>((event, emit) async {
      emit(const LoadingState());

      final result = await _getWaterTestHistoryUseCase(weeks: event.weeks);

      result.fold(
        onFailure: (failure) => emit(ErrorState(failure.message)),
        onSuccess: (data) => emit(SuccessState<WaterTestHistoryResModel>(data)),
      );
    });
  }
}*/