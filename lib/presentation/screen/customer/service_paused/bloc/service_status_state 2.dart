import '../../../../../domain/model/customer_model/service_status_model.dart';

sealed class ServiceStatusState {
  const ServiceStatusState();
}

class ServiceStatusInitialState extends ServiceStatusState {
  const ServiceStatusInitialState();
}

class ServiceStatusLoadingState extends ServiceStatusState {
  const ServiceStatusLoadingState();
}

class ServiceStatusLoadedState extends ServiceStatusState {
  final ServiceStatusResModel response;
  const ServiceStatusLoadedState(this.response);
}

class ServiceStatusErrorState extends ServiceStatusState {
  final String message;
  const ServiceStatusErrorState(this.message);
}