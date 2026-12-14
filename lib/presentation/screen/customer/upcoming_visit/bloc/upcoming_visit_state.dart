import '../../../../../domain/model/customer_model/upcoming_visit_model.dart';
import '../../../../../domain/model/customer_model/service_request_model.dart';
import '../../../login/bloc/login_state.dart';

import '../../../../../domain/model/customer_model/upcoming_visit_model.dart';
import '../../../../../domain/model/customer_model/service_request_model.dart';

sealed class UpcomingVisitState {
  const UpcomingVisitState();
}

class UpcomingVisitInitialState extends UpcomingVisitState {
  const UpcomingVisitInitialState();
}

class UpcomingVisitLoadingState extends UpcomingVisitState {
  const UpcomingVisitLoadingState();
}

class UpcomingVisitLoadedState extends UpcomingVisitState {
  final UpcomingVisitResModel response;
  const UpcomingVisitLoadedState(this.response);
}

class VisitNoteSuccessState extends UpcomingVisitState {
  final UpcomingVisitResModel response;
  final String message;
  const VisitNoteSuccessState({required this.response, required this.message});
}

class RescheduleSuccessState extends UpcomingVisitState {
  final ServiceRequestResModel response;
  final String message;
  const RescheduleSuccessState({required this.response, required this.message});
}

class VisitNotFoundErrorState extends UpcomingVisitState {
  final String message;
  const VisitNotFoundErrorState(this.message);
}

class UpcomingVisitErrorState extends UpcomingVisitState {
  final String message;
  const UpcomingVisitErrorState(this.message);
}

/*class VisitNoteSuccessState extends UiState<UpcomingVisitResModel> {
  final UpcomingVisitResModel response;
  final String message;

  const VisitNoteSuccessState({
    required this.response,
    required this.message,
  });
}

class RescheduleSuccessState extends UiState<ServiceRequestResModel> {
  final ServiceRequestResModel response;
  final String message;

  const RescheduleSuccessState({
    required this.response,
    required this.message,
  });
}

class VisitNotFoundErrorState extends UiState<UpcomingVisitResModel> {
  final String message;
  const VisitNotFoundErrorState(this.message);
}*/