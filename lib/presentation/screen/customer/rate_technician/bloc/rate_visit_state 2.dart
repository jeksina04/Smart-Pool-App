import '../../../../../domain/model/customer_model/rate_visit_model.dart';

sealed class RateVisitState {
  const RateVisitState();
}

class RateVisitInitialState extends RateVisitState {
  const RateVisitInitialState();
}

class RateVisitLoadingState extends RateVisitState {
  const RateVisitLoadingState();
}

class RateVisitSuccessState extends RateVisitState {
  final RateVisitResModel response;
  const RateVisitSuccessState(this.response);
}

class RateVisitErrorState extends RateVisitState {
  final String message;
  const RateVisitErrorState(this.message);
}