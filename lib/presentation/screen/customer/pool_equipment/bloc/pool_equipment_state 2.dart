import '../../../../../domain/model/customer_model/customer_pools_model.dart';

sealed class PoolEquipmentState {
  const PoolEquipmentState();
}

class PoolEquipmentInitialState extends PoolEquipmentState {
  const PoolEquipmentInitialState();
}

class PoolEquipmentLoadingState extends PoolEquipmentState {
  const PoolEquipmentLoadingState();
}

class PoolEquipmentLoadedState extends PoolEquipmentState {
  final CustomerPoolsResModel response;
  const PoolEquipmentLoadedState(this.response);
}

class PoolEquipmentErrorState extends PoolEquipmentState {
  final String message;
  const PoolEquipmentErrorState(this.message);
}