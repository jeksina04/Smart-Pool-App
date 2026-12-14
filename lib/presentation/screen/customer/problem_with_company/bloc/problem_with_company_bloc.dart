import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/problem_with_company/bloc/problem_with_company_state.dart';

import '../../../../../domain/model/customer_model/support_report_model.dart';
import '../../../../../domain/use_case/customer/media/get_photo_upload_url_use_case.dart';
import '../../../../../domain/use_case/customer/media/upload_photo_bytes_use_case.dart';
import '../../../../../domain/use_case/customer/support/create_support_report_use_case.dart';
import '../../../../../domain/use_case/customer/support/get_support_report_options_use_case.dart';
import '../../../login/bloc/login_state.dart';
import 'problem_with_company_event.dart';

class ProblemWithCompanyBloc extends Bloc<SupportReportEvent, SupportReportState> {
  final GetSupportReportOptionsUseCase _getSupportReportOptionsUseCase;
  final CreateSupportReportUseCase _createSupportReportUseCase;
  final GetPhotoUploadUrlUseCase _getPhotoUploadUrlUseCase;
  final UploadPhotoBytesUseCase _uploadPhotoBytesUseCase;

  ProblemWithCompanyBloc(
      this._getSupportReportOptionsUseCase,
      this._createSupportReportUseCase,
      this._getPhotoUploadUrlUseCase,
      this._uploadPhotoBytesUseCase,
      ) : super(const SupportReportInitialState()) {
    on<FetchSupportReportOptionsEvent>((event, emit) async {
      emit(const SupportReportLoadingState());
      final result = await _getSupportReportOptionsUseCase();
      result.fold(
        onFailure: (failure) => emit(SupportReportErrorState(failure.message)),
        onSuccess: (data) => emit(SupportReportOptionsLoadedState(data)),
      );
    });

    on<UploadSupportPhotoEvent>((event, emit) async {
      emit(const SupportPhotoUploadingState());
      try {
        final bytes = await event.photoFile.readAsBytes();
        final uploadRes = await _getPhotoUploadUrlUseCase(clientUuid: event.clientUuid);
        final uploadData = uploadRes.dataOrNull?.data;
        final uploadUrl = uploadData?.uploadUrl;
        final storageKey = uploadData?.storageKey;

        if (uploadUrl != null && storageKey != null) {
          final uploadResult = await _uploadPhotoBytesUseCase(uploadUrl: uploadUrl, bytes: bytes);
          if (uploadResult.isSuccess) {
            emit(SupportPhotoUploadedState(photoFile: event.photoFile, storageKey: storageKey));
            return;
          }
        }
        emit(const SupportPhotoUploadFailedState('Photo upload failed.'));
      } catch (_) {
        emit(const SupportPhotoUploadFailedState('Photo upload failed.'));
      }
    });

    on<SubmitSupportReportEvent>((event, emit) async {
      emit(const SupportReportLoadingState());
      final body = {
        'topic': event.topic,
        'text': event.text,
        'shareWithCompany': event.shareWithCompany,
        if (event.photoKeys.isNotEmpty) 'photoKeys': event.photoKeys,
      };

      final result = await _createSupportReportUseCase(
        body: body,
        idempotencyKey: event.idempotencyKey,
      );

      result.fold(
        onFailure: (failure) => emit(SupportReportErrorState(failure.message)),
        onSuccess: (data) => emit(SupportReportSubmittedState(data)),
      );
    });
  }
}

/*class SupportReportSubmittedState extends UiState {
  final CreateSupportReportResModel response;
  const SupportReportSubmittedState(this.response);
}

class SupportPhotoUploadingState extends UiState {
  const SupportPhotoUploadingState();
}

class SupportPhotoUploadedState extends UiState {
  final File photoFile;
  final String storageKey;
  const SupportPhotoUploadedState({
    required this.photoFile,
    required this.storageKey,
  });
}

class SupportPhotoUploadFailedState extends UiState {
  final String message;
  const SupportPhotoUploadFailedState(this.message);
}

class ProblemWithCompanyBloc extends Bloc<SupportReportEvent, UiState> {
  final GetSupportReportOptionsUseCase _getSupportReportOptionsUseCase;
  final CreateSupportReportUseCase _createSupportReportUseCase;
  final GetPhotoUploadUrlUseCase _getPhotoUploadUrlUseCase;
  final UploadPhotoBytesUseCase _uploadPhotoBytesUseCase;

  ProblemWithCompanyBloc(
      this._getSupportReportOptionsUseCase,
      this._createSupportReportUseCase,
      this._getPhotoUploadUrlUseCase,
      this._uploadPhotoBytesUseCase,
      ) : super(const IdleState()) {
    on<FetchSupportReportOptionsEvent>((event, emit) async {
      emit(const LoadingState());
      final result = await _getSupportReportOptionsUseCase();
      result.fold(
        onFailure: (failure) => emit(ErrorState(failure.message)),
        onSuccess: (data) => emit(SuccessState<SupportReportOptionsResModel>(data)),
      );
    });

    on<UploadSupportPhotoEvent>((event, emit) async {
      emit(const SupportPhotoUploadingState());
      try {
        final bytes = await event.photoFile.readAsBytes();
        final uploadRes = await _getPhotoUploadUrlUseCase(clientUuid: event.clientUuid);
        final uploadData = uploadRes.dataOrNull?.data;
        final uploadUrl = uploadData?.uploadUrl;
        final storageKey = uploadData?.storageKey;

        if (uploadUrl != null && storageKey != null) {
          final uploadResult = await _uploadPhotoBytesUseCase(
            uploadUrl: uploadUrl,
            bytes: bytes,
          );
          if (uploadResult.isSuccess) {
            emit(SupportPhotoUploadedState(
              photoFile: event.photoFile,
              storageKey: storageKey,
            ));
            return;
          }
          emit(SupportPhotoUploadFailedState(
            uploadResult.failureOrNull?.message ?? 'Photo upload failed.',
          ));
        } else {
          emit(SupportPhotoUploadFailedState(
            uploadRes.failureOrNull?.message ?? 'Failed to obtain upload URL.',
          ));
        }
      } catch (_) {
        emit(const SupportPhotoUploadFailedState('Photo upload failed.'));
      }
    });

    on<SubmitSupportReportEvent>((event, emit) async {
      emit(const LoadingState());
      final body = {
        'topic': event.topic,
        'text': event.text,
        'shareWithCompany': event.shareWithCompany,
        if (event.photoKeys.isNotEmpty) 'photoKeys': event.photoKeys,
      };

      final result = await _createSupportReportUseCase(
        body: body,
        idempotencyKey: event.idempotencyKey,
      );

      result.fold(
        onFailure: (failure) => emit(ErrorState(failure.message)),
        onSuccess: (data) => emit(SupportReportSubmittedState(data)),
      );
    });
  }
}*/