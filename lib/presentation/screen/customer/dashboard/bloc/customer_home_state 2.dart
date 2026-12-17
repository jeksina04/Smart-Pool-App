import '../../../../../domain/model/customer_model/customer_home_model.dart';

sealed class CustomerHomeState {
  const CustomerHomeState();
}

class CustomerHomeInitialState extends CustomerHomeState {
  const CustomerHomeInitialState();
}

class CustomerHomeLoadingState extends CustomerHomeState {
  const CustomerHomeLoadingState();
}

class CustomerHomeLoadedState extends CustomerHomeState {
  final CustomerHomeResModel response;
  final int unreadCount;
  final bool canSwitchCompany;

  const CustomerHomeLoadedState(
      this.response, {
        this.unreadCount = 0,
        this.canSwitchCompany = false,
      });
}

class CustomerHomeErrorState extends CustomerHomeState {
  final String message;
  const CustomerHomeErrorState(this.message);
}