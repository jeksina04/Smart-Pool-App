import 'dart:io';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/pool_care_support/bloc/support_chat_event.dart';
import 'package:flutter_skeleton/presentation/screen/customer/pool_care_support/bloc/support_chat_state.dart';

import '../../../../../domain/interactor/interactor.dart';
import '../../../../../domain/model/customer_model/support_chat_model.dart';
import '../../../../../domain/use_case/customer/media/upload_photo_bytes_use_case.dart';
import '../../../../../domain/use_case/customer/support/get_chat_photo_upload_url_use_case.dart';
import '../../../../../domain/use_case/customer/support/get_support_messages_use_case.dart';
import '../../../../../domain/use_case/customer/support/get_support_socket_auth_use_case.dart';
import '../../../../../domain/use_case/customer/support/mark_support_read_use_case.dart';
import '../../../../../domain/use_case/customer/support/send_support_message_use_case.dart';
import '../../../login/bloc/login_state.dart';

class SupportChatBloc extends Bloc<SupportChatEvent, SupportChatState> {
  final GetSupportMessagesUseCase _getSupportMessagesUseCase;
  final SendSupportMessageUseCase _sendSupportMessageUseCase;

  List<SupportMessageItemModel> _allMessages = [];
  String? _nextCursor;
  String? _status;
  SupportSocketAuthData? _socketAuth;

  SupportChatBloc(
      this._getSupportMessagesUseCase,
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
      final sendRes = await _sendSupportMessageUseCase(
        body: event.body,
        clientUuid: clientUuid,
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

/*class SupportChatLoadedState extends UiState {
  final List<SupportMessageItemModel> messages;
  final String? nextCursor;
  final String? status;
  final SupportSocketAuthData? socketAuth;
  final bool isSending;

  const SupportChatLoadedState({
    required this.messages,
    this.nextCursor,
    this.status,
    this.socketAuth,
    this.isSending = false,
  });

  SupportChatLoadedState copyWith({
    List<SupportMessageItemModel>? messages,
    String? nextCursor,
    String? status,
    SupportSocketAuthData? socketAuth,
    bool? isSending,
  }) {
    return SupportChatLoadedState(
      messages: messages ?? this.messages,
      nextCursor: nextCursor ?? this.nextCursor,
      status: status ?? this.status,
      socketAuth: socketAuth ?? this.socketAuth,
      isSending: isSending ?? this.isSending,
    );
  }
}

class SupportChatBloc extends Bloc<SupportChatEvent, UiState> {
  final GetSupportMessagesUseCase _getSupportMessagesUseCase;
  final SendSupportMessageUseCase _sendSupportMessageUseCase;
  final GetSupportSocketAuthUseCase _getSupportSocketAuthUseCase;
  final GetChatPhotoUploadUrlUseCase _getChatPhotoUploadUrlUseCase;
  final UploadPhotoBytesUseCase _uploadPhotoBytesUseCase;
  final MarkSupportReadUseCase _markSupportReadUseCase;

  List<SupportMessageItemModel> _allMessages = [];
  String? _nextCursor;
  String? _status;
  SupportSocketAuthData? _socketAuth;

  SupportChatBloc(
      this._getSupportMessagesUseCase,
      this._sendSupportMessageUseCase,
      this._getSupportSocketAuthUseCase,
      this._getChatPhotoUploadUrlUseCase,
      this._uploadPhotoBytesUseCase,
      this._markSupportReadUseCase,
      ) : super(const IdleState()) {
    on<FetchSupportMessagesEvent>((event, emit) async {
      emit(const LoadingState());

      try {
        final res = await _getSupportMessagesUseCase(
          limit: event.limit,
          before: event.before,
        );

        final chatData = res.dataOrNull?.data;

        if (res.isFailure || chatData == null) {
          emit(ErrorState(
            res.failureOrNull?.message ?? 'Failed to load support chat.',
          ));
          return;
        }

        _allMessages = chatData.items ?? [];
        _allMessages = _allMessages.reversed.toList();
        _nextCursor = chatData.nextCursor;
        _status = chatData.status;

        try {
          final socketRes = await _getSupportSocketAuthUseCase();
          _socketAuth = socketRes.dataOrNull?.data;
        } catch (_) {}

        try {
          await _markSupportReadUseCase();
        } catch (_) {}

        emit(SupportChatLoadedState(
          messages: List.from(_allMessages),
          nextCursor: _nextCursor,
          status: _status,
          socketAuth: _socketAuth,
        ));
      } catch (e) {
        emit(ErrorState(
          e is HttpException ? e.message : 'Failed to load support chat.',
        ));
      }
    });

    on<SendSupportMessageEvent>((event, emit) async {
      if (state is SupportChatLoadedState) {
        emit(
          (state as SupportChatLoadedState).copyWith(isSending: true),
        );
      }

      try {
        final clientUuid = _generateUuidV4();
        String? attachmentStorageKey;

        if (event.imageFile != null) {
          final uploadRes = await _getChatPhotoUploadUrlUseCase(
            clientUuid: clientUuid,
          );

          final uploadData = uploadRes.dataOrNull?.data;
          final uploadUrl = uploadData?.uploadUrl;
          attachmentStorageKey = uploadData?.storageKey;

          if (uploadUrl != null && uploadUrl.isNotEmpty) {
            final bytes = await event.imageFile!.readAsBytes();

            await _uploadPhotoBytesUseCase(
              uploadUrl: uploadUrl,
              bytes: bytes,
            );
          }
        }

        final sendRes = await _sendSupportMessageUseCase(
          body: event.body,
          clientUuid: clientUuid,
          attachmentStorageKey: attachmentStorageKey,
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
      } catch (e) {
        if (state is SupportChatLoadedState) {
          emit(
            (state as SupportChatLoadedState).copyWith(isSending: false),
          );
        }

        emit(ErrorState(
          e is HttpException ? e.message : 'Failed to send message.',
        ));
      }
    });

    on<MarkSupportReadEvent>((event, emit) async {
      try {
        await _markSupportReadUseCase();
      } catch (_) {}
    });
  }

  String _generateUuidV4() {
    final Random random = Random.secure();
    final List<int> values =
    List<int>.generate(16, (_) => random.nextInt(256));

    values[6] = (values[6] & 0x0f) | 0x40;
    values[8] = (values[8] & 0x3f) | 0x80;

    final StringBuffer buffer = StringBuffer();

    for (int i = 0; i < 16; i++) {
      if (i == 4 || i == 6 || i == 8 || i == 10) {
        buffer.write('-');
      }
      buffer.write(values[i].toRadixString(16).padLeft(2, '0'));
    }

    return buffer.toString();
  }
}*/