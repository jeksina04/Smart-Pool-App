import 'dart:io';
import '../../../../../domain/model/customer_model/support_report_model.dart';

sealed class SupportReportState {
  const SupportReportState();
}

class SupportReportInitialState extends SupportReportState {
  const SupportReportInitialState();
}

class SupportReportLoadingState extends SupportReportState {
  const SupportReportLoadingState();
}

class SupportReportOptionsLoadedState extends SupportReportState {
  final SupportReportOptionsResModel response;
  const SupportReportOptionsLoadedState(this.response);
}

class SupportPhotoUploadingState extends SupportReportState {
  const SupportPhotoUploadingState();
}

class SupportPhotoUploadedState extends SupportReportState {
  final File photoFile;
  final String storageKey;
  const SupportPhotoUploadedState({required this.photoFile, required this.storageKey});
}

class SupportPhotoUploadFailedState extends SupportReportState {
  final String message;
  const SupportPhotoUploadFailedState(this.message);
}

class SupportReportSubmittedState extends SupportReportState {
  final CreateSupportReportResModel response;
  const SupportReportSubmittedState(this.response);
}

class SupportReportErrorState extends SupportReportState {
  final String message;
  const SupportReportErrorState(this.message);
}