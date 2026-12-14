import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../domain/interactor/interactor.dart';
import '../../../../../domain/model/customer_model/upcoming_visit_model.dart';
import '../../../../../domain/use_case/customer/services/create_service_request_use_case.dart';
import '../../../../../domain/use_case/customer/visits/get_upcoming_visit_detail_use_case.dart';
import '../../../../../domain/use_case/customer/visits/update_visit_note_use_case.dart';
import '../../../login/bloc/login_state.dart';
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

/*class UpcomingVisitBloc extends Bloc<UpcomingVisitEvent, UiState> {
  final GetUpcomingVisitDetailUseCase _getUpcomingVisitDetailUseCase;
  final UpdateVisitNoteUseCase _updateVisitNoteUseCase;
  final CreateServiceRequestUseCase _createServiceRequestUseCase;

  UpcomingVisitBloc(
      this._getUpcomingVisitDetailUseCase,
      this._updateVisitNoteUseCase,
      this._createServiceRequestUseCase,
      ) : super(const IdleState()) {
    on<FetchUpcomingVisitDetailEvent>((event, emit) async {
      emit(const LoadingState());

      final result = await _getUpcomingVisitDetailUseCase(visitId: event.visitId);

      result.fold(
        onFailure: (failure) {
          if (failure.message.contains('404') || failure.message.contains('not found')) {
            emit(VisitNotFoundErrorState(failure.message));
          } else {
            emit(ErrorState(failure.message));
          }
        },
        onSuccess: (data) => emit(SuccessState<UpcomingVisitResModel>(data)),
      );
    });

    on<UpdateUpcomingVisitNoteEvent>((event, emit) async {
      emit(const LoadingState());

      final result = await _updateVisitNoteUseCase(
        visitId: event.visitId,
        note: event.note,
        idempotencyKey: event.idempotencyKey,
      );

      result.fold(
        onFailure: (failure) => emit(ErrorState(failure.message)),
        onSuccess: (data) => emit(VisitNoteSuccessState(
          response: data,
          message: 'Note saved successfully.',
        )),
      );
    });

    on<SubmitRescheduleRequestEvent>((event, emit) async {
      emit(const LoadingState());

      final body = {
        "kind": "reschedule",
        "visitId": event.visitId,
        "serviceType": "Reschedule visit",
        "preferredDate": event.preferredDate,
        "notes": event.notes ?? "",
        "photoKeys": [],
      };

      final result = await _createServiceRequestUseCase(
        body: body,
        idempotencyKey: event.idempotencyKey,
      );

      result.fold(
        onFailure: (failure) => emit(ErrorState(failure.message)),
        onSuccess: (res) {
          final msg = res.data?.message ?? res.message ?? 'reschedule_success';
          emit(RescheduleSuccessState(
            response: res,
            message: msg,
          ));
        },
      );
    });
  }
}*/