import '../../../../../domain/model/customer_model/service_request_model.dart';

sealed class RequestServiceState {
  const RequestServiceState();
}

class RequestServiceInitialState extends RequestServiceState {
  const RequestServiceInitialState();
}

class RequestServiceLoadingState extends RequestServiceState {
  const RequestServiceLoadingState();
}

class ServiceOptionsLoadedState extends RequestServiceState {
  final ServiceRequestOptionsResModel response;
  const ServiceOptionsLoadedState(this.response);
}

class ServiceRequestSubmittedState extends RequestServiceState {
  final ServiceRequestResModel response;
  const ServiceRequestSubmittedState(this.response);
}

class PhotoUploadedSuccessState extends RequestServiceState {
  final String message;
  const PhotoUploadedSuccessState(this.message);
}

class RequestServiceErrorState extends RequestServiceState {
  final String message;
  const RequestServiceErrorState(this.message);
}