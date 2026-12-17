import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../domain/use_case/customer/dashboard/get_notifications_use_case.dart';
import '../../../../../domain/use_case/customer/notifications/accept_invitation_use_case.dart';
import '../../../../../domain/use_case/customer/notifications/decline_invitation_use_case.dart';
import '../../../../../domain/use_case/customer/notifications/mark_notifications_read_use_case.dart';
import 'notification_event.dart';
import 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final GetNotificationsUseCase _getNotificationsUseCase;
  final MarkNotificationsReadUseCase _markNotificationsReadUseCase;
  final AcceptInvitationUseCase _acceptInvitationUseCase;
  final DeclineInvitationUseCase _declineInvitationUseCase;

  NotificationBloc(
      this._getNotificationsUseCase,
      this._markNotificationsReadUseCase,
      this._acceptInvitationUseCase,
      this._declineInvitationUseCase,
      ) : super(const NotificationInitialState()) {
    on<FetchNotificationsEvent>(_onFetchNotifications);
    on<MarkAllReadEvent>(_onMarkAllRead);
    on<MarkSingleNotificationReadEvent>(_onMarkSingleNotificationRead);
    on<AcceptInvitationEvent>(_onAcceptInvitation);
    on<DeclineInvitationEvent>(_onDeclineInvitation);
  }

  Future<void> _onMarkSingleNotificationRead(
      MarkSingleNotificationReadEvent event,
      Emitter<NotificationState> emit,
      ) async {
    try {
      // 1. Send POST /api/mob/customer/notifications/read with notificationId to the backend
      await _markNotificationsReadUseCase(
        notificationId: event.notificationId,
        readThrough: event.readThrough,
      );

      // 2. Fetch updated notification list and unread count directly from the server
      final result = await _getNotificationsUseCase(limit: 50);

      result.fold(
        onFailure: (failure) => emit(NotificationErrorState(failure.message)),
        onSuccess: (data) => emit(NotificationLoadedState(data)),
      );
    } catch (_) {}
  }

  Future<void> _onFetchNotifications(
      FetchNotificationsEvent event,
      Emitter<NotificationState> emit,
      ) async {
    emit(const NotificationLoadingState());
    final result = await _getNotificationsUseCase(limit: event.limit);

    result.fold(
      onFailure: (failure) => emit(NotificationErrorState(failure.message)),
      onSuccess: (data) => emit(NotificationLoadedState(data)),
    );
  }

  Future<void> _onMarkAllRead(
      MarkAllReadEvent event,
      Emitter<NotificationState> emit,
      ) async {
    try {
      await _markNotificationsReadUseCase();
      final result = await _getNotificationsUseCase(limit: 50);
      result.fold(
        onFailure: (failure) => emit(NotificationErrorState(failure.message)),
        onSuccess: (data) => emit(NotificationLoadedState(data)),
      );
    } catch (_) {}
  }

  Future<void> _onAcceptInvitation(
      AcceptInvitationEvent event,
      Emitter<NotificationState> emit,
      ) async {
    try {
      await _acceptInvitationUseCase(id: event.invitationId);
      await _markNotificationsReadUseCase(notificationId: event.invitationId);

      final result = await _getNotificationsUseCase(limit: 50);
      result.fold(
        onFailure: (failure) => emit(NotificationErrorState(failure.message)),
        onSuccess: (data) => emit(NotificationLoadedState(data)),
      );
    } catch (_) {}
  }

  Future<void> _onDeclineInvitation(
      DeclineInvitationEvent event,
      Emitter<NotificationState> emit,
      ) async {
    try {
      await _declineInvitationUseCase(id: event.invitationId);
      await _markNotificationsReadUseCase(notificationId: event.invitationId);

      final result = await _getNotificationsUseCase(limit: 50);
      result.fold(
        onFailure: (failure) => emit(NotificationErrorState(failure.message)),
        onSuccess: (data) => emit(NotificationLoadedState(data)),
      );
    } catch (_) {}
  }
}