import '../../../../../domain/model/customer_model/pool_health_model.dart';

sealed class PoolHealthState {
  const PoolHealthState();
}

class PoolHealthInitialState extends PoolHealthState {
  const PoolHealthInitialState();
}

class PoolHealthLoadingState extends PoolHealthState {
  const PoolHealthLoadingState();
}

class PoolHealthLoadedState extends PoolHealthState {
  final PoolHealthResModel response;
  const PoolHealthLoadedState(this.response);
}

class PoolHealthErrorState extends PoolHealthState {
  final String message;
  const PoolHealthErrorState(this.message);
}