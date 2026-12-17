import '../../../../../domain/model/customer_model/customer_notification_model.dart';

sealed class NotificationState {
  const NotificationState();
}

class NotificationInitialState extends NotificationState {
  const NotificationInitialState();
}

class NotificationLoadingState extends NotificationState {
  const NotificationLoadingState();
}

class NotificationLoadedState extends NotificationState {
  final NotificationResModel response;
  const NotificationLoadedState(this.response);
}

class NotificationErrorState extends NotificationState {
  final String message;
  const NotificationErrorState(this.message);
}