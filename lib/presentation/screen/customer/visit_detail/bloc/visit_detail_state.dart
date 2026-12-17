import '../../../../../domain/model/customer_model/visit_detail_model.dart';

sealed class VisitDetailState {
  const VisitDetailState();
}

class VisitDetailInitialState extends VisitDetailState {
  const VisitDetailInitialState();
}

class VisitDetailLoadingState extends VisitDetailState {
  const VisitDetailLoadingState();
}

class VisitDetailLoadedState extends VisitDetailState {
  final VisitDetailResModel response;
  const VisitDetailLoadedState(this.response);
}

class VisitDetailErrorState extends VisitDetailState {
  final String message;
  const VisitDetailErrorState(this.message);
}