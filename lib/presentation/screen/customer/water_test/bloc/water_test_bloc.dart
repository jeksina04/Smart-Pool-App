import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/water_test/bloc/water_test_state.dart';
import '../../../../../domain/use_case/customer/pool_health/get_water_test_history_use_case.dart';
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