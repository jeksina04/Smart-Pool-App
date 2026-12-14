import 'dart:io';

abstract class SupportReportEvent {}

class FetchSupportReportOptionsEvent extends SupportReportEvent {}

class SubmitSupportReportEvent extends SupportReportEvent {
  final String topic;
  final String text;
  final bool shareWithCompany;
  final List<String> photoKeys;
  final String? idempotencyKey;

  SubmitSupportReportEvent({
    required this.topic,
    required this.text,
    required this.shareWithCompany,
    this.photoKeys = const [],
    this.idempotencyKey,
  });
}

class UploadSupportPhotoEvent extends SupportReportEvent {
  final File photoFile;
  final String clientUuid;

  UploadSupportPhotoEvent({
    required this.photoFile,
    required this.clientUuid,
  });
}