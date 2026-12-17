abstract class GreenPoolRecoveryEvent {
  const GreenPoolRecoveryEvent();
}

class FetchQuotedAddOnDetailEvent extends GreenPoolRecoveryEvent {
  final String addOnId;
  const FetchQuotedAddOnDetailEvent(this.addOnId);
}

class UploadPhotoEvent extends GreenPoolRecoveryEvent {
  final List<int> bytes;
  final String clientUuid;

  const UploadPhotoEvent({
    required this.bytes,
    required this.clientUuid,
  });
}

class SubmitQuotedAddOnRequestEvent extends GreenPoolRecoveryEvent {
  final String addOnId;
  final List<String> photoKeys;
  final String? notes;
  final String? preferredDate;

  const SubmitQuotedAddOnRequestEvent({
    required this.addOnId,
    required this.photoKeys,
    this.notes,
    this.preferredDate,
  });
}