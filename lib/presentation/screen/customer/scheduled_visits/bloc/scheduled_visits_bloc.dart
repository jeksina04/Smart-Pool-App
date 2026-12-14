import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../data/storage/storage.dart';
import '../../../../../domain/model/customer_model/scheduled_visits_model.dart';
import '../../../../../domain/use_case/customer/visits/get_scheduled_visits_use_case.dart';
import '../../../../../domain/use_case/customer/visits/mark_visit_available_use_case.dart';
import '../../../../../domain/use_case/customer/visits/mark_visit_unavailable_use_case.dart';
import 'scheduled_visits_event.dart';
import 'scheduled_visits_state.dart';

class ScheduledVisitsBloc extends Bloc<ScheduledVisitsEvent, ScheduledVisitsState> {
  final GetScheduledVisitsUseCase _getScheduledVisitsUseCase;
  final MarkVisitUnavailableUseCase _markVisitUnavailableUseCase;
  final MarkVisitAvailableUseCase _markVisitAvailableUseCase;

  ScheduledVisitsBloc(
      this._getScheduledVisitsUseCase,
      this._markVisitUnavailableUseCase,
      this._markVisitAvailableUseCase,
      ) : super(const ScheduledVisitsInitialState()) {
    on<FetchScheduledVisitsEvent>(_onFetchVisits);
    on<MarkVisitUnavailableEvent>(_onMarkUnavailable);
    on<MarkVisitAvailableEvent>(_onMarkAvailable);
  }

  Future<void> _onFetchVisits(
      FetchScheduledVisitsEvent event,
      Emitter<ScheduledVisitsState> emit,
      ) async {
    emit(const ScheduledVisitsLoadingState());
    final resResult = await _getScheduledVisitsUseCase();
    final res = resResult.dataOrNull;

    if (resResult.isFailure || res == null) {
      emit(ScheduledVisitsErrorState(resResult.failureOrNull?.message ?? 'Failed to load visits.'));
      return;
    }

    final updatedData = _applyOverrides(res.data);
    emit(ScheduledVisitsLoadedState(
      ScheduledVisitsResModel(
        success: res.success,
        message: res.message,
        data: updatedData,
      ),
    ));
  }

  Future<void> _onMarkUnavailable(
      MarkVisitUnavailableEvent event,
      Emitter<ScheduledVisitsState> emit,
      ) async {
    emit(const ScheduledVisitsLoadingState());
    try {
      final actionResResult = await _markVisitUnavailableUseCase(
        visitId: event.visitId,
        reason: event.reason,
        note: event.note,
        idempotencyKey: event.idempotencyKey,
      );

      final actionRes = actionResResult.dataOrNull;
      if (actionResResult.isFailure || actionRes == null) {
        emit(ScheduledVisitsErrorState(actionResResult.failureOrNull?.message ?? 'Failed to update visit availability.'));
        return;
      }

      final targetVisitId = event.visitId;
      final labelText = event.reason;

      // Persist unavailable visit reason to Storage
      final storage = GetIt.I.get<StorageService>();
      final map = Map<String, String>.from(storage.unavailableVisits);
      map[targetVisitId] = labelText;
      storage.unavailableVisits = map;

      final updatedVisitsResult = await _getScheduledVisitsUseCase();
      final updatedVisits = updatedVisitsResult.dataOrNull;
      final mergedData = _applyOverrides(updatedVisits?.data);
      final toastMsg = actionRes.message ?? 'Visit marked unavailable';

      emit(VisitActionSuccessState(
        toastMessage: toastMsg,
        updatedData: ScheduledVisitsResModel(
          success: true,
          message: updatedVisits?.message,
          data: mergedData,
        ),
      ));
    } catch (e) {
      emit(ScheduledVisitsErrorState(e is HttpException ? e.message : 'Failed to update visit availability.'));
    }
  }

  Future<void> _onMarkAvailable(
      MarkVisitAvailableEvent event,
      Emitter<ScheduledVisitsState> emit,
      ) async {
    emit(const ScheduledVisitsLoadingState());
    try {
      final actionResResult = await _markVisitAvailableUseCase(
        visitId: event.visitId,
        idempotencyKey: event.idempotencyKey,
      );

      final actionRes = actionResResult.dataOrNull;
      if (actionResResult.isFailure || actionRes == null) {
        emit(ScheduledVisitsErrorState(actionResResult.failureOrNull?.message ?? 'Failed to mark visit available.'));
        return;
      }

      final targetVisitId = event.visitId;

      // Remove from Storage
      final storage = GetIt.I.get<StorageService>();
      final map = Map<String, String>.from(storage.unavailableVisits);
      map.remove(targetVisitId);
      storage.unavailableVisits = map;

      final updatedVisitsResult = await _getScheduledVisitsUseCase();
      final updatedVisits = updatedVisitsResult.dataOrNull;
      final mergedData = _applyOverrides(updatedVisits?.data);
      final toastMsg = actionRes.message ?? "You're back on the schedule.";

      emit(VisitActionSuccessState(
        toastMessage: toastMsg,
        updatedData: ScheduledVisitsResModel(
          success: true,
          message: updatedVisits?.message,
          data: mergedData,
        ),
      ));
    } catch (e) {
      emit(ScheduledVisitsErrorState(e is HttpException ? e.message : 'Failed to mark visit available.'));
    }
  }

  ScheduledVisitsData? _applyOverrides(ScheduledVisitsData? data) {
    if (data == null) return null;

    final storage = GetIt.I.get<StorageService>();
    final savedOverrides = storage.unavailableVisits;

    ScheduledVisitModel? next = data.nextVisit;
    if (next != null && next.id != null && savedOverrides.containsKey(next.id)) {
      final label = savedOverrides[next.id]!;
      next = ScheduledVisitModel(
        id: next.id,
        scheduledDate: next.scheduledDate,
        estimatedArrival: next.estimatedArrival,
        serviceType: next.serviceType,
        kind: next.kind,
        workOrder: next.workOrder,
        technicianName: next.technicianName,
        vehicle: next.vehicle,
        status: 'skipped',
        notAvailable: NotAvailableModel(reason: label, label: label, canUndo: true),
        canMarkNotAvailable: true,
      );
    }

    final comingUp = data.comingUp.map((v) {
      if (v.id != null && savedOverrides.containsKey(v.id)) {
        final label = savedOverrides[v.id]!;
        return ScheduledVisitModel(
          id: v.id,
          scheduledDate: v.scheduledDate,
          estimatedArrival: v.estimatedArrival,
          serviceType: v.serviceType,
          kind: v.kind,
          workOrder: v.workOrder,
          technicianName: v.technicianName,
          vehicle: v.vehicle,
          status: 'skipped',
          notAvailable: NotAvailableModel(reason: label, label: label, canUndo: true),
          canMarkNotAvailable: true,
        );
      }
      return v;
    }).toList();

    return ScheduledVisitsData(
      nextVisit: next,
      comingUp: comingUp,
      unavailableReasons: data.unavailableReasons,
      reminderNote: data.reminderNote,
    );
  }
}

/*class ScheduledVisitsBloc extends Bloc<ScheduledVisitsEvent, UiState> {
  final GetScheduledVisitsUseCase _getScheduledVisitsUseCase;
  final MarkVisitUnavailableUseCase _markVisitUnavailableUseCase;
  final MarkVisitAvailableUseCase _markVisitAvailableUseCase;

  ScheduledVisitsBloc(
      this._getScheduledVisitsUseCase,
      this._markVisitUnavailableUseCase,
      this._markVisitAvailableUseCase,
      ) : super(const IdleState()) {
    on<FetchScheduledVisitsEvent>((event, emit) async {
      emit(const LoadingState());
      try {
        final resResult = await _getScheduledVisitsUseCase();
        final res = resResult.dataOrNull;

        if (resResult.isFailure || res == null) {
          emit(ErrorState(resResult.failureOrNull?.message ?? 'Failed to load scheduled visits.'));
          return;
        }

        final updatedData = _applyOverrides(res.data);

        emit(SuccessState<ScheduledVisitsResModel>(
          ScheduledVisitsResModel(
            success: res.success,
            message: res.message,
            data: updatedData,
          ),
        ));
      } catch (e) {
        String msg = e is HttpException ? e.message : 'Failed to load scheduled visits.';
        emit(ErrorState(msg));
      }
    });

    on<MarkVisitUnavailableEvent>((event, emit) async {
      emit(const LoadingState());
      try {
        final actionResResult = await _markVisitUnavailableUseCase(
          visitId: event.visitId,
          reason: event.reason,
          note: event.note,
          idempotencyKey: event.idempotencyKey,
        );

        final actionRes = actionResResult.dataOrNull;
        if (actionResResult.isFailure || actionRes == null) {
          emit(ErrorState(actionResResult.failureOrNull?.message ?? 'Failed to update visit availability.'));
          return;
        }

        final targetVisitId = actionRes.data?.visitId ?? event.visitId;
        final labelText = actionRes.data?.reasonLabel ?? actionRes.data?.reason ?? event.reason;

        // Persist unavailable visit reason to Hive Storage
        final storage = GetIt.I.get<StorageService>();
        final map = Map<String, String>.from(storage.unavailableVisits);
        map[targetVisitId] = labelText;
        storage.unavailableVisits = map;

        final updatedVisitsResult = await _getScheduledVisitsUseCase();
        final updatedVisits = updatedVisitsResult.dataOrNull;
        final mergedData = _applyOverrides(updatedVisits?.data);
        final toastMsg = actionRes.data?.message ?? actionRes.message ?? 'visit_marked_unavailable';

        emit(VisitActionSuccessState(
          toastMessage: toastMsg,
          updatedData: ScheduledVisitsResModel(
            success: true,
            message: updatedVisits?.message,
            data: mergedData,
          ),
        ));
      } catch (e) {
        String msg = e is HttpException ? e.message : 'Failed to update visit availability.';
        emit(ErrorState(msg));
      }
    });

    on<MarkVisitAvailableEvent>((event, emit) async {
      emit(const LoadingState());
      try {
        final actionResResult = await _markVisitAvailableUseCase(
          visitId: event.visitId,
          idempotencyKey: event.idempotencyKey,
        );

        final actionRes = actionResResult.dataOrNull;
        if (actionResResult.isFailure || actionRes == null) {
          emit(ErrorState(actionResResult.failureOrNull?.message ?? 'Failed to mark visit available.'));
          return;
        }

        final targetVisitId = actionRes.data?.visitId ?? event.visitId;

        // Remove from Hive Storage
        final storage = GetIt.I.get<StorageService>();
        final map = Map<String, String>.from(storage.unavailableVisits);
        map.remove(targetVisitId);
        storage.unavailableVisits = map;

        final updatedVisitsResult = await _getScheduledVisitsUseCase();
        final updatedVisits = updatedVisitsResult.dataOrNull;
        final mergedData = _applyOverrides(updatedVisits?.data);
        final toastMsg = actionRes.data?.message ?? actionRes.message ?? "You're back on the schedule.";

        emit(VisitActionSuccessState(
          toastMessage: toastMsg,
          updatedData: ScheduledVisitsResModel(
            success: true,
            message: updatedVisits?.message,
            data: mergedData,
          ),
        ));
      } catch (e) {
        String msg = e is HttpException ? e.message : 'Failed to mark visit available.';
        emit(ErrorState(msg));
      }
    });
  }

  // Applies stored unavailable reasons from Hive disk storage on top of API response
  ScheduledVisitsData? _applyOverrides(ScheduledVisitsData? data) {
    if (data == null) return null;

    final storage = GetIt.I.get<StorageService>();
    final savedOverrides = storage.unavailableVisits;

    ScheduledVisitModel? next = data.nextVisit;
    if (next != null && next.id != null && savedOverrides.containsKey(next.id)) {
      final label = savedOverrides[next.id]!;
      next = ScheduledVisitModel(
        id: next.id,
        scheduledDate: next.scheduledDate,
        estimatedArrival: next.estimatedArrival,
        serviceType: next.serviceType,
        kind: next.kind,
        workOrder: next.workOrder,
        technicianName: next.technicianName,
        vehicle: next.vehicle,
        status: 'skipped',
        notAvailable: NotAvailableModel(reason: label, label: label, canUndo: true),
        canMarkNotAvailable: true,
      );
    }

    final comingUp = data.comingUp.map((v) {
      if (v.id != null && savedOverrides.containsKey(v.id)) {
        final label = savedOverrides[v.id]!;
        return ScheduledVisitModel(
          id: v.id,
          scheduledDate: v.scheduledDate,
          estimatedArrival: v.estimatedArrival,
          serviceType: v.serviceType,
          kind: v.kind,
          workOrder: v.workOrder,
          technicianName: v.technicianName,
          vehicle: v.vehicle,
          status: 'skipped',
          notAvailable: NotAvailableModel(reason: label, label: label, canUndo: true),
          canMarkNotAvailable: true,
        );
      }
      return v;
    }).toList();

    return ScheduledVisitsData(
      nextVisit: next,
      comingUp: comingUp,
      unavailableReasons: data.unavailableReasons,
      reminderNote: data.reminderNote,
    );
  }
}*/