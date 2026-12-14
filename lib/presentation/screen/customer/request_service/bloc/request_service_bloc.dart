import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../domain/model/customer_model/service_request_model.dart';
import '../../../../../domain/use_case/customer/media/get_photo_upload_url_use_case.dart';
import '../../../../../domain/use_case/customer/media/upload_photo_bytes_use_case.dart';
import '../../../../../domain/use_case/customer/services/create_service_request_use_case.dart';
import '../../../../../domain/use_case/customer/services/get_service_request_options_use_case.dart';
import '../../../login/bloc/login_state.dart';
import 'request_service_event.dart';

import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../domain/model/customer_model/service_request_model.dart';
import '../../../../../domain/use_case/customer/media/get_photo_upload_url_use_case.dart';
import '../../../../../domain/use_case/customer/media/upload_photo_bytes_use_case.dart';
import '../../../../../domain/use_case/customer/services/create_service_request_use_case.dart';
import '../../../../../domain/use_case/customer/services/get_service_request_options_use_case.dart';
import 'request_service_event.dart';
import 'request_service_state.dart';

class RequestServiceBloc extends Bloc<RequestServiceEvent, RequestServiceState> {
  final GetServiceRequestOptionsUseCase _getServiceRequestOptionsUseCase;
  final GetPhotoUploadUrlUseCase _getPhotoUploadUrlUseCase;
  final UploadPhotoBytesUseCase _uploadPhotoBytesUseCase;
  final CreateServiceRequestUseCase _createServiceRequestUseCase;
  final List<String> _uploadedPhotoKeys = [];

  List<String> get uploadedPhotoKeys => List.unmodifiable(_uploadedPhotoKeys);

  void removePhotoKeyAt(int index) {
    if (index >= 0 && index < _uploadedPhotoKeys.length) {
      _uploadedPhotoKeys.removeAt(index);
    }
  }

  RequestServiceBloc(
      this._getServiceRequestOptionsUseCase,
      this._getPhotoUploadUrlUseCase,
      this._uploadPhotoBytesUseCase,
      this._createServiceRequestUseCase,
      ) : super(const RequestServiceInitialState()) {
    on<FetchServiceRequestOptionsEvent>((event, emit) async {
      emit(const RequestServiceLoadingState());

      final result = await _getServiceRequestOptionsUseCase();

      result.fold(
        onFailure: (failure) => emit(RequestServiceErrorState(failure.message)),
        onSuccess: (data) => emit(ServiceOptionsLoadedState(data)),
      );
    });

    on<UploadPhotoEvent>((event, emit) async {
      final uploadRes = await _getPhotoUploadUrlUseCase(clientUuid: event.clientUuid);
      final uploadData = uploadRes.dataOrNull?.data;
      final uploadUrl = uploadData?.uploadUrl;
      final storageKey = uploadData?.storageKey;

      if (uploadUrl != null && storageKey != null) {
        final uploadResult = await _uploadPhotoBytesUseCase(uploadUrl: uploadUrl, bytes: event.imageBytes);
        if (uploadResult.isSuccess) {
          _uploadedPhotoKeys.add(storageKey);
          emit(const PhotoUploadedSuccessState("Photo uploaded successfully."));
        } else {
          emit(RequestServiceErrorState(uploadResult.failureOrNull?.message ?? "Photo upload failed."));
        }
      } else {
        emit(RequestServiceErrorState(uploadRes.failureOrNull?.message ?? "Failed to get upload URL."));
      }
    });

    on<SubmitServiceRequestEvent>((event, emit) async {
      emit(const RequestServiceLoadingState());
      final key = 'key_${DateTime.now().microsecondsSinceEpoch}';
      final body = <String, dynamic>{
        'kind': event.kind,
        'serviceType': event.serviceType,
        if (event.preferredDate != null && event.preferredDate!.isNotEmpty)
          'preferredDate': event.preferredDate,
        'notes': event.notes,
        'photoKeys': event.photoKeys,
      };

      final result = await _createServiceRequestUseCase(
        body: body,
        idempotencyKey: key,
      );

      result.fold(
        onFailure: (failure) => emit(RequestServiceErrorState(failure.message)),
        onSuccess: (data) => emit(ServiceRequestSubmittedState(data)),
      );
    });
  }
}

/*class RequestServiceBloc extends Bloc<RequestServiceEvent, UiState> {
  final GetServiceRequestOptionsUseCase _getServiceRequestOptionsUseCase;
  final GetPhotoUploadUrlUseCase _getPhotoUploadUrlUseCase;
  final UploadPhotoBytesUseCase _uploadPhotoBytesUseCase;
  final CreateServiceRequestUseCase _createServiceRequestUseCase;
  final List<String> _uploadedPhotoKeys = [];

  List<String> get uploadedPhotoKeys => List.unmodifiable(_uploadedPhotoKeys);

  void removePhotoKeyAt(int index) {
    if (index >= 0 && index < _uploadedPhotoKeys.length) {
      _uploadedPhotoKeys.removeAt(index);
    }
  }

  RequestServiceBloc(
      this._getServiceRequestOptionsUseCase,
      this._getPhotoUploadUrlUseCase,
      this._uploadPhotoBytesUseCase,
      this._createServiceRequestUseCase,
      ) : super(const IdleState()) {
    on<FetchServiceRequestOptionsEvent>((event, emit) async {
      emit(const LoadingState());

      final result = await _getServiceRequestOptionsUseCase();

      result.fold(
        onFailure: (failure) => emit(ErrorState(failure.message)),
        onSuccess: (data) => emit(SuccessState<ServiceRequestOptionsResModel>(data)),
      );
    });

    on<UploadPhotoEvent>((event, emit) async {
      try {
        final uploadRes = await _getPhotoUploadUrlUseCase(clientUuid: event.clientUuid);
        final uploadData = uploadRes.dataOrNull?.data;
        final uploadUrl = uploadData?.uploadUrl;
        final storageKey = uploadData?.storageKey;

        if (uploadUrl != null && storageKey != null) {
          final uploadResult = await _uploadPhotoBytesUseCase(uploadUrl: uploadUrl, bytes: event.imageBytes);
          if (uploadResult.isSuccess) {
            _uploadedPhotoKeys.add(storageKey);
            emit(const SuccessState<String>("Photo uploaded successfully."));
          } else {
            emit(ErrorState(uploadResult.failureOrNull?.message ?? "Photo upload failed."));
          }
        } else {
          emit(ErrorState(uploadRes.failureOrNull?.message ?? "Failed to get upload URL."));
        }
      } catch (e) {
        emit(const ErrorState("Photo upload failed."));
      }
    });

    on<SubmitServiceRequestEvent>((event, emit) async {
      emit(const LoadingState());
      try {
        final key = 'key_${DateTime.now().microsecondsSinceEpoch}';
        final body = <String, dynamic>{
          'kind': event.kind,
          'serviceType': event.serviceType,
          if (event.preferredDate != null && event.preferredDate!.isNotEmpty)
            'preferredDate': event.preferredDate,
          'notes': event.notes,
          'photoKeys': event.photoKeys,
        };

        final result = await _createServiceRequestUseCase(
          body: body,
          idempotencyKey: key,
        );

        result.fold(
          onFailure: (failure) => emit(ErrorState(failure.message)),
          onSuccess: (data) => emit(SuccessState<ServiceRequestResModel>(data)),
        );
      } catch (e) {
        String msg = e is HttpException ? e.message : 'Failed to submit service request.';
        emit(ErrorState(msg));
      }
    });
  }
}*/