import '../../../../../domain/model/customer_model/customer_history_model.dart';

sealed class HistoryState {
  const HistoryState();
}

class HistoryInitialState extends HistoryState {
  const HistoryInitialState();
}

class HistoryLoadingState extends HistoryState {
  const HistoryLoadingState();
}

class HistoryLoadedState extends HistoryState {
  final CustomerHistoryResModel response;
  const HistoryLoadedState(this.response);
}

class HistoryErrorState extends HistoryState {
  final String message;
  const HistoryErrorState(this.message);
}