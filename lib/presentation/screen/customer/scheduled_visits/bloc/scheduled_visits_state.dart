import '../../../../../domain/model/customer_model/scheduled_visits_model.dart';

sealed class ScheduledVisitsState {
  const ScheduledVisitsState();
}

class ScheduledVisitsInitialState extends ScheduledVisitsState {
  const ScheduledVisitsInitialState();
}

class ScheduledVisitsLoadingState extends ScheduledVisitsState {
  const ScheduledVisitsLoadingState();
}

class ScheduledVisitsLoadedState extends ScheduledVisitsState {
  final ScheduledVisitsResModel response;
  const ScheduledVisitsLoadedState(this.response);
}

class VisitActionSuccessState extends ScheduledVisitsState {
  final String toastMessage;
  final ScheduledVisitsResModel updatedData;
  const VisitActionSuccessState({required this.toastMessage, required this.updatedData});
}

class ScheduledVisitsErrorState extends ScheduledVisitsState {
  final String message;
  const ScheduledVisitsErrorState(this.message);
}

/*import '../../../../../domain/model/customer_model/scheduled_visits_model.dart';
import '../../../login/bloc/login_state.dart';

class VisitActionSuccessState extends UiState<ScheduledVisitsResModel> {
  final String toastMessage;
  final ScheduledVisitsResModel updatedData;

  const VisitActionSuccessState({
    required this.toastMessage,
    required this.updatedData,
  });
}*/