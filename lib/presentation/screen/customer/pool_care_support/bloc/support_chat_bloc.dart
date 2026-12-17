import 'dart:io';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/pool_care_support/bloc/support_chat_event.dart';
import 'package:flutter_skeleton/presentation/screen/customer/pool_care_support/bloc/support_chat_state.dart';

import '../../../../../domain/model/customer_model/support_chat_model.dart';
import '../../../../../domain/use_case/customer/support/get_support_messages_use_case.dart';
import '../../../../../domain/use_case/customer/support/get_chat_photo_upload_url_use_case.dart';
import '../../../../../domain/use_case/customer/media/upload_photo_bytes_use_case.dart';
import '../../../../../domain/use_case/customer/support/send_support_message_use_case.dart';

class SupportChatBloc extends Bloc<SupportChatEvent, SupportChatState> {
  final GetSupportMessagesUseCase _getSupportMessagesUseCase;
  final GetChatPhotoUploadUrlUseCase _getChatPhotoUploadUrlUseCase;
  final UploadPhotoBytesUseCase _uploadPhotoBytesUseCase;
  final SendSupportMessageUseCase _sendSupportMessageUseCase;

  List<SupportMessageItemModel> _allMessages = [];
  String? _nextCursor;
  String? _status;
  SupportSocketAuthData? _socketAuth;

  SupportChatBloc(
      this._getSupportMessagesUseCase,
      this._getChatPhotoUploadUrlUseCase,
      this._uploadPhotoBytesUseCase,
      this._sendSupportMessageUseCase,
      ) : super(const SupportChatInitialState()) {
    on<FetchSupportMessagesEvent>((event, emit) async {
      emit(const SupportChatLoadingState());
      final res = await _getSupportMessagesUseCase(
        limit: event.limit,
        before: event.before,
      );

      final chatData = res.dataOrNull?.data;
      if (res.isFailure || chatData == null) {
        emit(SupportChatErrorState(res.failureOrNull?.message ?? 'Failed to load chat.'));
        return;
      }

      _allMessages = (chatData.items ?? []).reversed.toList();
      _nextCursor = chatData.nextCursor;
      _status = chatData.status;

      emit(SupportChatLoadedState(
        messages: List.from(_allMessages),
        nextCursor: _nextCursor,
        status: _status,
        socketAuth: _socketAuth,
      ));
    });

    on<SendSupportMessageEvent>((event, emit) async {
      if (state is SupportChatLoadedState) {
        emit((state as SupportChatLoadedState).copyWith(isSending: true));
      }

      final clientUuid = _generateUuidV4();
      String? storageKey;

      // Handle image upload if attached
      if (event.imageFile != null) {
        try {
          final bytes = await event.imageFile!.readAsBytes();
          final urlRes = await _getChatPhotoUploadUrlUseCase(clientUuid: clientUuid);
          final uploadData = urlRes.dataOrNull?.data;
          final uploadUrl = uploadData?.uploadUrl;
          storageKey = uploadData?.storageKey;

          if (uploadUrl != null && storageKey != null) {
            await _uploadPhotoBytesUseCase(uploadUrl: uploadUrl, bytes: bytes);
          }
        } catch (_) {}
      }

      final sendRes = await _sendSupportMessageUseCase(
        body: event.body,
        clientUuid: clientUuid,
        attachmentStorageKey: storageKey,
        idempotencyKey: clientUuid,
      );

      final sentMessage = sendRes.dataOrNull?.data;
      if (sentMessage != null) {
        _allMessages.add(sentMessage);
      }

      emit(SupportChatLoadedState(
        messages: List.from(_allMessages),
        nextCursor: _nextCursor,
        status: _status,
        socketAuth: _socketAuth,
        isSending: false,
      ));
    });
  }

  String _generateUuidV4() {
    final Random random = Random.secure();
    final List<int> values = List<int>.generate(16, (_) => random.nextInt(256));
    values[6] = (values[6] & 0x0f) | 0x40;
    values[8] = (values[8] & 0x3f) | 0x80;
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < 16; i++) {
      if (i == 4 || i == 6 || i == 8 || i == 10) buffer.write('-');
      buffer.write(values[i].toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}