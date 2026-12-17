import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../domain/use_case/customer/profile/get_customer_plan_use_case.dart';
import '../../../../../domain/use_case/customer_billing/my_plan/request_plan_change_use_case.dart';
import '../../../../../util/uuid_util.dart';
import 'my_plan_event.dart';
import 'my_plan_state.dart';

class MyPlanBloc extends Bloc<MyPlanEvent, MyPlanState> {
  final GetCustomerPlanUseCase _getCustomerPlanUseCase;
  final RequestPlanChangeUseCase _requestPlanChangeUseCase;

  MyPlanBloc(
      this._getCustomerPlanUseCase,
      this._requestPlanChangeUseCase,
      ) : super(const MyPlanInitialState()) {
    on<FetchMyPlanEvent>(_onFetchPlan);
    on<SubmitPlanChangeRequestEvent>(_onSubmitChangeRequest);
  }

  Future<void> _onFetchPlan(
      FetchMyPlanEvent event,
      Emitter<MyPlanState> emit,
      ) async {
    emit(const MyPlanLoadingState());

    final result = await _getCustomerPlanUseCase();

    result.fold(
      onFailure: (failure) => emit(MyPlanErrorState(failure.message)),
      onSuccess: (response) {
        if (response.data != null) {
          emit(MyPlanLoadedState(response.data!));
        } else {
          emit(const MyPlanErrorState('Failed to load plan details.'));
        }
      },
    );
  }

  Future<void> _onSubmitChangeRequest(
      SubmitPlanChangeRequestEvent event,
      Emitter<MyPlanState> emit,
      ) async {
    final currentState = state;
    emit(const PlanChangeRequestSubmittingState());

    final key = UuidUtil.generateV4();

    final result = await _requestPlanChangeUseCase(
      desiredPlanId: event.desiredPlanId,
      desiredFrequency: event.desiredFrequency,
      notes: event.notes,
      idempotencyKey: key,
    );

    result.fold(
      onFailure: (failure) {
        emit(MyPlanErrorState(failure.message));
        if (currentState is MyPlanLoadedState) {
          emit(currentState);
        }
      },
      onSuccess: (res) {
        final msg = res.data?.message ?? 'Plan change request submitted successfully.';
        emit(PlanChangeRequestSuccessState(msg));
        add(const FetchMyPlanEvent());
      },
    );
  }
}