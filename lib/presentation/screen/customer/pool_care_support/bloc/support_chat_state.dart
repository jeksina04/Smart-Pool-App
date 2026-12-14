import '../../../../../domain/model/customer_model/support_chat_model.dart';

sealed class SupportChatState {
  const SupportChatState();
}

class SupportChatInitialState extends SupportChatState {
  const SupportChatInitialState();
}

class SupportChatLoadingState extends SupportChatState {
  const SupportChatLoadingState();
}

class SupportChatLoadedState extends SupportChatState {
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

class SupportChatErrorState extends SupportChatState {
  final String message;
  const SupportChatErrorState(this.message);
}