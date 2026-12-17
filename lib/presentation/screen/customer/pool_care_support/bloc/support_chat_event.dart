import 'dart:io';

abstract class SupportChatEvent {
  const SupportChatEvent();
}

class FetchSupportMessagesEvent extends SupportChatEvent {
  final int limit;
  final String? before;
  const FetchSupportMessagesEvent({this.limit = 50, this.before});
}

class SendSupportMessageEvent extends SupportChatEvent {
  final String body;
  final File? imageFile;

  const SendSupportMessageEvent({
    required this.body,
    this.imageFile,
  });
}