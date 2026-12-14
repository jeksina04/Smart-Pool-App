abstract class RequestServiceEvent {
  const RequestServiceEvent();
}

class FetchServiceRequestOptionsEvent extends RequestServiceEvent {
  const FetchServiceRequestOptionsEvent();
}

class UploadPhotoEvent extends RequestServiceEvent {
  final List<int> imageBytes;
  final String clientUuid;

  const UploadPhotoEvent({required this.imageBytes, required this.clientUuid});
}

class SubmitServiceRequestEvent extends RequestServiceEvent {
  final String kind;
  final String serviceType;
  final String? preferredDate;
  final String notes;
  final List<String> photoKeys;

  const SubmitServiceRequestEvent({
    this.kind = 'service',
    required this.serviceType,
    this.preferredDate,
    required this.notes,
    required this.photoKeys,
  });
}