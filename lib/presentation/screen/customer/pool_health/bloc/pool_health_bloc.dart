import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/pool_health/bloc/pool_health_state.dart';
import '../../../../../domain/use_case/customer/pool_health/get_pool_health_use_case.dart';

abstract class PoolHealthEvent {
  const PoolHealthEvent();
}

class FetchPoolHealthEvent extends PoolHealthEvent {
  const FetchPoolHealthEvent();
}

class PoolHealthBloc extends Bloc<PoolHealthEvent, PoolHealthState> {
  final GetPoolHealthUseCase _getPoolHealthUseCase;

  PoolHealthBloc(this._getPoolHealthUseCase) : super(const PoolHealthInitialState()) {
    on<FetchPoolHealthEvent>((event, emit) async {
      emit(const PoolHealthLoadingState());

      final result = await _getPoolHealthUseCase();

      result.fold(
        onFailure: (failure) => emit(PoolHealthErrorState(failure.message)),
        onSuccess: (data) => emit(PoolHealthLoadedState(data)),
      );
    });
  }
}

/*abstract class PoolHealthEvent {
  const PoolHealthEvent();
}

class FetchPoolHealthEvent extends PoolHealthEvent {
  const FetchPoolHealthEvent();
}

class PoolHealthBloc extends Bloc<PoolHealthEvent, UiState> {
  final GetPoolHealthUseCase _getPoolHealthUseCase;

  PoolHealthBloc(this._getPoolHealthUseCase) : super(const IdleState()) {
    on<FetchPoolHealthEvent>((event, emit) async {
      emit(const LoadingState());
      final result = await _getPoolHealthUseCase();

      result.fold(
        onFailure: (failure) => emit(ErrorState(failure.message)),
        onSuccess: (data) => emit(SuccessState<PoolHealthResModel>(data)),
      );
    });
  }
}*/