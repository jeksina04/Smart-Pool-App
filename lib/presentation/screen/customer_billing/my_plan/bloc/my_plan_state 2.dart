import '../../../../../domain/model/customer_model/customer_plan_model.dart';

abstract class MyPlanState {
  const MyPlanState();
}

class MyPlanInitialState extends MyPlanState {
  const MyPlanInitialState();
}

class MyPlanLoadingState extends MyPlanState {
  const MyPlanLoadingState();
}

class MyPlanLoadedState extends MyPlanState {
  final CustomerPlanData data;
  const MyPlanLoadedState(this.data);
}

class MyPlanErrorState extends MyPlanState {
  final String message;
  const MyPlanErrorState(this.message);
}

class PlanChangeRequestSubmittingState extends MyPlanState {
  const PlanChangeRequestSubmittingState();
}

class PlanChangeRequestSuccessState extends MyPlanState {
  final String message;
  const PlanChangeRequestSuccessState(this.message);
}