import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/rate_technician/bloc/rate_visit_state.dart';

import '../../../../../domain/use_case/customer/visits/rate_visit_use_case.dart';
import 'rate_visit_event.dart';

class RateVisitBloc extends Bloc<RateVisitEvent, RateVisitState> {
  final RateVisitUseCase _rateVisitUseCase;

  RateVisitBloc(this._rateVisitUseCase) : super(const RateVisitInitialState()) {
    on<SubmitVisitRatingEvent>((event, emit) async {
      emit(const RateVisitLoadingState());

      final result = await _rateVisitUseCase(
        visitId: event.visitId,
        rating: event.rating,
        feedback: event.feedback,
        idempotencyKey: event.idempotencyKey,
      );

      result.fold(
        onFailure: (failure) => emit(RateVisitErrorState(failure.message)),
        onSuccess: (data) => emit(RateVisitSuccessState(data)),
      );
    });
  }
}