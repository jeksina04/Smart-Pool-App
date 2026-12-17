abstract class NotificationEvent {
  const NotificationEvent();
}

class FetchNotificationsEvent extends NotificationEvent {
  final int limit;
  const FetchNotificationsEvent({this.limit = 50});
}

class MarkAllReadEvent extends NotificationEvent {
  const MarkAllReadEvent();
}

class MarkSingleNotificationReadEvent extends NotificationEvent {
  final String? notificationId;
  final String? readThrough;
  const MarkSingleNotificationReadEvent({this.notificationId, this.readThrough});
}

class AcceptInvitationEvent extends NotificationEvent {
  final String invitationId;
  const AcceptInvitationEvent({required this.invitationId});
}

class DeclineInvitationEvent extends NotificationEvent {
  final String invitationId;
  const DeclineInvitationEvent({required this.invitationId});
}