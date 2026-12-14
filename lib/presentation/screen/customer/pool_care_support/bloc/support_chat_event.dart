import 'dart:io';

abstract class SupportChatEvent {}

class FetchSupportMessagesEvent extends SupportChatEvent {
  final int limit;
  final String? before;

  FetchSupportMessagesEvent({this.limit = 50, this.before});
}

class SendSupportMessageEvent extends SupportChatEvent {
  final String body;
  final File? imageFile;

  SendSupportMessageEvent({required this.body, this.imageFile});
}

class MarkSupportReadEvent extends SupportChatEvent {}