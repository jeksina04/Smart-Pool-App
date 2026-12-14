import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../domain/model/customer_model/add_on_checkout_model.dart';
import '../../../../../domain/model/customer_model/add_ons_model.dart';
import '../../../../../domain/use_case/customer/add_ons/get_add_on_detail_use_case.dart';
import '../../../../../domain/use_case/customer/add_ons/get_add_ons_use_case.dart';
import '../../../../../domain/use_case/customer/add_ons/submit_add_on_order_use_case.dart';
import '../../../../../domain/use_case/customer/media/get_photo_upload_url_use_case.dart';
import '../../../../../domain/use_case/customer/media/upload_photo_bytes_use_case.dart';
import 'green_pool_recovery_event.dart';
import 'green_pool_recovery_state.dart';

class GreenPoolRecoveryBloc extends Bloc<GreenPoolRecoveryEvent, GreenPoolRecoveryState> {
  final GetAddOnsUseCase _getAddOnsUseCase;
  final GetAddOnDetailUseCase _getAddOnDetailUseCase;
  final GetPhotoUploadUrlUseCase _getPhotoUploadUrlUseCase;
  final UploadPhotoBytesUseCase _uploadPhotoBytesUseCase;
  final SubmitAddOnOrderUseCase _submitAddOnOrderUseCase;

  GreenPoolRecoveryBloc(
      this._getAddOnsUseCase,
      this._getAddOnDetailUseCase,
      this._getPhotoUploadUrlUseCase,
      this._uploadPhotoBytesUseCase,
      this._submitAddOnOrderUseCase,
      ) : super(const GreenPoolRecoveryInitialState()) {
    on<FetchQuotedAddOnDetailEvent>((event, emit) async {
      emit(const GreenPoolRecoveryLoadingState());
      try {
        String? targetId = event.addOnId;

        if (targetId.isEmpty) {
          final addOnsResult = await _getAddOnsUseCase();
          final addOnsList = addOnsResult.dataOrNull?.data?.addOns ?? [];
          final quotedAddOn = addOnsList.firstWhere(
                (item) => !item.buyable || item.pricing == 'quote' || item.name?.toLowerCase().contains('green') == true,
            orElse: () => addOnsList.isNotEmpty ? addOnsList.first : AddOnItemModel(),
          );
          targetId = quotedAddOn.id;
        }

        if (targetId != null && targetId.isNotEmpty) {
          final res = await _getAddOnDetailUseCase(id: targetId);
          res.fold(
            onFailure: (failure) => emit(GreenPoolRecoveryErrorState(failure.message)),
            onSuccess: (data) => emit(QuotedAddOnDetailLoadedState(data)),
          );
        } else {
          emit(const GreenPoolRecoveryErrorState('Service detail not found.'));
        }
      } catch (e) {
        String msg = e is HttpException ? e.message : 'Failed to load service detail.';
        emit(GreenPoolRecoveryErrorState(msg));
      }
    });

    on<UploadPhotoEvent>((event, emit) async {
      emit(const GreenPoolRecoveryLoadingState());
      try {
        final uploadRes = await _getPhotoUploadUrlUseCase(clientUuid: event.clientUuid);
        final uploadData = uploadRes.dataOrNull?.data;
        final uploadUrl = uploadData?.uploadUrl;
        final storageKey = uploadData?.storageKey;

        if (uploadUrl == null || storageKey == null) {
          emit(GreenPoolRecoveryErrorState(uploadRes.failureOrNull?.message ?? 'Failed to obtain photo upload URL.'));
          return;
        }

        final uploadBytesResult = await _uploadPhotoBytesUseCase(uploadUrl: uploadUrl, bytes: event.bytes);
        uploadBytesResult.fold(
          onFailure: (failure) => emit(GreenPoolRecoveryErrorState(failure.message)),
          onSuccess: (_) => emit(PhotoUploadSuccessState(storageKey: storageKey, bytes: event.bytes)),
        );
      } catch (e) {
        String msg = e is HttpException ? e.message : 'Failed to upload photo.';
        emit(GreenPoolRecoveryErrorState(msg));
      }
    });

    on<SubmitQuotedAddOnRequestEvent>((event, emit) async {
      emit(const GreenPoolRecoveryLoadingState());

      final res = await _submitAddOnOrderUseCase(
        addOnId: event.addOnId,
        photoKeys: event.photoKeys,
        notes: event.notes,
        preferredDate: event.preferredDate,
      );

      res.fold(
        onFailure: (failure) {
          if (failure is ValidationFailure) {
            emit(const GreenPoolRecoveryErrorState("Please upload at least 2 required photos of your pool."));
          } else {
            emit(GreenPoolRecoveryErrorState(failure.message));
          }
        },
        onSuccess: (data) => emit(QuotedAddOnOrderSuccessState(data)),
      );
    });
  }
}

/*import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../domain/model/customer_model/add_on_checkout_model.dart';
import '../../../../../domain/model/customer_model/add_ons_model.dart';
import '../../../../../domain/use_case/customer/add_ons/get_add_on_detail_use_case.dart';
import '../../../../../domain/use_case/customer/add_ons/get_add_ons_use_case.dart';
import '../../../../../domain/use_case/customer/add_ons/submit_add_on_order_use_case.dart';
import '../../../../../domain/use_case/customer/media/get_photo_upload_url_use_case.dart';
import '../../../../../domain/use_case/customer/media/upload_photo_bytes_use_case.dart';
import '../../../login/bloc/login_state.dart';
import 'green_pool_recovery_event.dart';

class PhotoUploadSuccessState extends UiState {
  final String storageKey;
  final List<int> bytes;

  const PhotoUploadSuccessState({
    required this.storageKey,
    required this.bytes,
  });
}

class GreenPoolRecoveryBloc extends Bloc<GreenPoolRecoveryEvent, UiState> {
  final GetAddOnsUseCase _getAddOnsUseCase;
  final GetAddOnDetailUseCase _getAddOnDetailUseCase;
  final GetPhotoUploadUrlUseCase _getPhotoUploadUrlUseCase;
  final UploadPhotoBytesUseCase _uploadPhotoBytesUseCase;
  final SubmitAddOnOrderUseCase _submitAddOnOrderUseCase;

  GreenPoolRecoveryBloc(
      this._getAddOnsUseCase,
      this._getAddOnDetailUseCase,
      this._getPhotoUploadUrlUseCase,
      this._uploadPhotoBytesUseCase,
      this._submitAddOnOrderUseCase,
      ) : super(const IdleState()) {
    on<FetchQuotedAddOnDetailEvent>((event, emit) async {
      emit(const LoadingState());
      try {
        String? targetId = event.addOnId;

        // Fallback: If no addOnId was passed, lookup customer add-ons and find quoted add-on
        if (targetId.isEmpty) {
          final addOnsResult = await _getAddOnsUseCase();
          final addOnsList = addOnsResult.dataOrNull?.data?.addOns ?? [];
          final quotedAddOn = addOnsList.firstWhere(
                (item) => !item.buyable || item.pricing == 'quote' || item.name?.toLowerCase().contains('green') == true,
            orElse: () => addOnsList.isNotEmpty ? addOnsList.first : AddOnItemModel(),
          );
          targetId = quotedAddOn.id;
        }

        if (targetId != null && targetId.isNotEmpty) {
          final res = await _getAddOnDetailUseCase(id: targetId);
          res.fold(
            onFailure: (failure) => emit(ErrorState(failure.message)),
            onSuccess: (data) => emit(SuccessState<AddOnDetailResModel>(data)),
          );
        } else {
          emit(const ErrorState('Service detail not found.'));
        }
      } catch (e) {
        String msg = e is HttpException ? e.message : 'Failed to load service detail.';
        emit(ErrorState(msg));
      }
    });

    on<UploadPhotoEvent>((event, emit) async {
      emit(const LoadingState());
      try {
        final uploadRes = await _getPhotoUploadUrlUseCase(clientUuid: event.clientUuid,);

        final uploadData = uploadRes.dataOrNull?.data;
        final uploadUrl = uploadData?.uploadUrl;
        final storageKey = uploadData?.storageKey;

        if (uploadUrl == null || storageKey == null) {
          emit(ErrorState(uploadRes.failureOrNull?.message ?? 'Failed to obtain photo upload URL.'));
          return;
        }

        final uploadBytesResult = await _uploadPhotoBytesUseCase(
          uploadUrl: uploadUrl,
          bytes: event.bytes,
        );

        uploadBytesResult.fold(
          onFailure: (failure) => emit(ErrorState(failure.message)),
          onSuccess: (_) => emit(PhotoUploadSuccessState(
            storageKey: storageKey,
            bytes: event.bytes,
          )),
        );
      } catch (e) {
        String msg = e is HttpException ? e.message : 'Failed to upload photo.';
        emit(ErrorState(msg));
      }
    });

    on<SubmitQuotedAddOnRequestEvent>((event, emit) async {
      emit(const LoadingState());

      final res = await _submitAddOnOrderUseCase(
        addOnId: event.addOnId,
        photoKeys: event.photoKeys,
        notes: event.notes,
        preferredDate: event.preferredDate,
      );

      res.fold(
        onFailure: (failure) {
          if (failure is ValidationFailure) {
            emit(const ErrorState("Please upload at least 2 required photos of your pool."));
          } else {
            emit(ErrorState(failure.message));
          }
        },
        onSuccess: (data) => emit(SuccessState<AddOnOrderResModel>(data)),
      );
    });
  }
}*/