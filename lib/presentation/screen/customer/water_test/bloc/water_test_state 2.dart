import '../../../../../domain/model/customer_model/water_test_history_model.dart';

sealed class WaterTestState {
  const WaterTestState();
}

class WaterTestInitialState extends WaterTestState {
  const WaterTestInitialState();
}

class WaterTestLoadingState extends WaterTestState {
  const WaterTestLoadingState();
}

class WaterTestLoadedState extends WaterTestState {
  final WaterTestHistoryResModel response;
  const WaterTestLoadedState(this.response);
}

class WaterTestErrorState extends WaterTestState {
  final String message;
  const WaterTestErrorState(this.message);
}