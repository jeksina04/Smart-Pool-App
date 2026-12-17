import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../domain/use_case/customer/services/create_service_request_use_case.dart';
import '../../../../../domain/use_case/customer/visits/get_upcoming_visit_detail_use_case.dart';
import '../../../../../domain/use_case/customer/visits/update_visit_note_use_case.dart';
import 'upcoming_visit_event.dart';
import 'upcoming_visit_state.dart';

class UpcomingVisitBloc extends Bloc<UpcomingVisitEvent, UpcomingVisitState> {
  final GetUpcomingVisitDetailUseCase _getUpcomingVisitDetailUseCase;
  final UpdateVisitNoteUseCase _updateVisitNoteUseCase;
  final CreateServiceRequestUseCase _createServiceRequestUseCase;

  UpcomingVisitBloc(
      this._getUpcomingVisitDetailUseCase,
      this._updateVisitNoteUseCase,
      this._createServiceRequestUseCase,
      ) : super(const UpcomingVisitInitialState()) {
    on<FetchUpcomingVisitDetailEvent>((event, emit) async {
      emit(const UpcomingVisitLoadingState());

      final result = await _getUpcomingVisitDetailUseCase(visitId: event.visitId);

      result.fold(
        onFailure: (failure) {
          if (failure.message.contains('404') || failure.message.contains('not found')) {
            emit(VisitNotFoundErrorState(failure.message));
          } else {
            emit(UpcomingVisitErrorState(failure.message));
          }
        },
        onSuccess: (data) => emit(UpcomingVisitLoadedState(data)),
      );
    });

    on<UpdateUpcomingVisitNoteEvent>((event, emit) async {
      emit(const UpcomingVisitLoadingState());

      final result = await _updateVisitNoteUseCase(
        visitId: event.visitId,
        note: event.note,
        idempotencyKey: event.idempotencyKey,
      );

      result.fold(
        onFailure: (failure) => emit(UpcomingVisitErrorState(failure.message)),
        onSuccess: (data) => emit(VisitNoteSuccessState(
          response: data,
          message: 'Note saved successfully.',
        )),
      );
    });
  }
}