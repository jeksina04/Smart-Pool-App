import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/pool_equipment/bloc/pool_equipment_event.dart';
import 'package:flutter_skeleton/presentation/screen/customer/pool_equipment/bloc/pool_equipment_state.dart';

import '../../../../../domain/use_case/customer/pool_health/get_customer_pools_use_case.dart';

class PoolEquipmentBloc extends Bloc<PoolEquipmentEvent, PoolEquipmentState> {
  final GetCustomerPoolsUseCase _getCustomerPoolsUseCase;

  PoolEquipmentBloc(this._getCustomerPoolsUseCase) : super(const PoolEquipmentInitialState()) {
    on<FetchPoolEquipmentEvent>((event, emit) async {
      emit(const PoolEquipmentLoadingState());

      final result = await _getCustomerPoolsUseCase();

      result.fold(
        onFailure: (failure) => emit(PoolEquipmentErrorState(failure.message)),
        onSuccess: (data) => emit(PoolEquipmentLoadedState(data)),
      );
    });
  }
}