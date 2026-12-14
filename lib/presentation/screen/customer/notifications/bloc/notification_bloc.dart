import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../domain/model/customer_model/customer_notification_model.dart';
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
      if (state is NotificationLoadedState) {
        final currentRes = (state as NotificationLoadedState).response;
        final items = currentRes.data?.items ?? [];

        final updatedItems = items.map((item) {
          if (item.id == event.notificationId) {
            return NotificationItemModel(
              id: item.id,
              type: item.type,
              title: item.title,
              body: item.body,
              createdAt: item.createdAt,
              target: item.target,
              read: true,
            );
          }
          return item;
        }).toList();

        final unread = currentRes.data?.unreadCount ?? 0;
        final newUnread = unread > 0 ? unread - 1 : 0;

        final updatedRes = NotificationResModel(
          success: currentRes.success,
          data: NotificationData(
            unreadCount: newUnread,
            readThrough: currentRes.data?.readThrough,
            items: updatedItems,
          ),
        );

        emit(NotificationLoadedState(updatedRes));
      }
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

      // POST /api/mob/customer/notifications/read with {"notificationId": event.invitationId}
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

      // POST /api/mob/customer/notifications/read with {"notificationId": event.invitationId}
      await _markNotificationsReadUseCase(notificationId: event.invitationId);

      final result = await _getNotificationsUseCase(limit: 50);
      result.fold(
        onFailure: (failure) => emit(NotificationErrorState(failure.message)),
        onSuccess: (data) => emit(NotificationLoadedState(data)),
      );
    } catch (_) {}
  }
}

/*import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../domain/model/customer_model/customer_notification_model.dart';
import '../../../../../domain/use_case/customer/dashboard/get_notifications_use_case.dart';
import '../../../../../domain/use_case/customer/notifications/accept_invitation_use_case.dart';
import '../../../../../domain/use_case/customer/notifications/decline_invitation_use_case.dart';
import '../../../../../domain/use_case/customer/notifications/mark_notifications_read_use_case.dart';
import '../../../login/bloc/login_state.dart';
import 'notification_event.dart';

class NotificationBloc extends Bloc<NotificationEvent, UiState> {
  final GetNotificationsUseCase _getNotificationsUseCase;
  final MarkNotificationsReadUseCase _markNotificationsReadUseCase;
  final AcceptInvitationUseCase _acceptInvitationUseCase;
  final DeclineInvitationUseCase _declineInvitationUseCase;

  NotificationBloc(
      this._getNotificationsUseCase,
      this._markNotificationsReadUseCase,
      this._acceptInvitationUseCase,
      this._declineInvitationUseCase,
      ) : super(const IdleState()) {
    on<FetchNotificationsEvent>((event, emit) async {
      emit(const LoadingState());
      final result = await _getNotificationsUseCase(limit: event.limit);

      result.fold(
        onFailure: (failure) => emit(ErrorState(failure.message)),
        onSuccess: (data) => emit(SuccessState<NotificationResModel>(data)),
      );
    });

    on<MarkAllReadEvent>((event, emit) async {
      try {
        await _markNotificationsReadUseCase();
        final result = await _getNotificationsUseCase(limit: 50);
        final res = result.dataOrNull;

        if (res != null) {
          final updatedItems = res.data?.items?.map((item) {
            return NotificationItemModel(
              id: item.id,
              type: item.type,
              title: item.title,
              body: item.body,
              createdAt: item.createdAt,
              target: item.target,
              read: true,
            );
          }).toList();

          final updatedRes = NotificationResModel(
            success: res.success,
            data: NotificationData(
              unreadCount: 0,
              readThrough: res.data?.readThrough,
              items: updatedItems ?? [],
            ),
          );

          emit(SuccessState<NotificationResModel>(updatedRes));
        }
      } catch (_) {
        if (state is SuccessState<NotificationResModel>) {
          final currentState = state as SuccessState<NotificationResModel>;
          final currentItems = currentState.loginResponse.data?.items?.map((item) {
            return NotificationItemModel(
              id: item.id,
              type: item.type,
              title: item.title,
              body: item.body,
              createdAt: item.createdAt,
              target: item.target,
              read: true,
            );
          }).toList();

          final updatedRes = NotificationResModel(
            success: true,
            data: NotificationData(
              unreadCount: 0,
              readThrough: currentState.loginResponse.data?.readThrough,
              items: currentItems ?? [],
            ),
          );
          emit(SuccessState<NotificationResModel>(updatedRes));
        }
      }
    });

    on<AcceptInvitationEvent>((event, emit) async {
      try {
        await _acceptInvitationUseCase(id: event.invitationId);
        final result = await _getNotificationsUseCase(limit: 50);
        result.fold(
          onFailure: (failure) => emit(ErrorState(failure.message)),
          onSuccess: (data) => emit(SuccessState<NotificationResModel>(data)),
        );
      } catch (_) {}
    });

    on<DeclineInvitationEvent>((event, emit) async {
      try {
        await _declineInvitationUseCase(id: event.invitationId);
        final result = await _getNotificationsUseCase(limit: 50);
        result.fold(
          onFailure: (failure) => emit(ErrorState(failure.message)),
          onSuccess: (data) => emit(SuccessState<NotificationResModel>(data)),
        );
      } catch (_) {}
    });
  }
}*/