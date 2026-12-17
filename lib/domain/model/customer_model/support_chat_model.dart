// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'support_chat_model.g.dart';

@JsonSerializable(explicitToJson: true)
class SupportMessagesResModel {
  final bool? success;
  final String? message;
  final SupportMessagesData? data;

  SupportMessagesResModel({this.success, this.message, this.data});

  factory SupportMessagesResModel.fromJson(Map<String, dynamic> json) => _$SupportMessagesResModelFromJson(json);
  Map<String, dynamic> toJson() => _$SupportMessagesResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class SupportMessagesData {
  final List<SupportMessageItemModel>? items;
  final String? nextCursor;
  final String? status;

  SupportMessagesData({this.items, this.nextCursor, this.status});

  factory SupportMessagesData.fromJson(Map<String, dynamic> json) => _$SupportMessagesDataFromJson(json);
  Map<String, dynamic> toJson() => _$SupportMessagesDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class SupportMessageItemModel {
  final String? id;
  final String? customerId;
  final String? sender; // "homeowner", "office"
  final bool? automated;
  final String? body;
  final String? attachmentMediaId;
  final String? attachmentUrl;
  final String? sentAt;
  final String? readAt;

  SupportMessageItemModel({
    this.id,
    this.customerId,
    this.sender,
    this.automated,
    this.body,
    this.attachmentMediaId,
    this.attachmentUrl,
    this.sentAt,
    this.readAt,
  });

  factory SupportMessageItemModel.fromJson(Map<String, dynamic> json) => _$SupportMessageItemModelFromJson(json);
  Map<String, dynamic> toJson() => _$SupportMessageItemModelToJson(this);

  bool get isHomeowner => sender?.toLowerCase() == 'homeowner';
  bool get isOffice => sender?.toLowerCase() == 'office';
  bool get isAutomated => automated ?? false;
}

@JsonSerializable(explicitToJson: true)
class SendMessageResModel {
  final bool? success;
  final String? message;
  final SupportMessageItemModel? data;

  SendMessageResModel({this.success, this.message, this.data});

  factory SendMessageResModel.fromJson(Map<String, dynamic> json) => _$SendMessageResModelFromJson(json);
  Map<String, dynamic> toJson() => _$SendMessageResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class SupportSocketAuthResModel {
  final bool? success;
  final String? message;
  final SupportSocketAuthData? data;

  SupportSocketAuthResModel({this.success, this.message, this.data});

  factory SupportSocketAuthResModel.fromJson(Map<String, dynamic> json) => _$SupportSocketAuthResModelFromJson(json);
  Map<String, dynamic> toJson() => _$SupportSocketAuthResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class SupportSocketAuthData {
  final List<String>? rooms;
  final String? event;
  final int? expiresAt;

  SupportSocketAuthData({this.rooms, this.event, this.expiresAt});

  factory SupportSocketAuthData.fromJson(Map<String, dynamic> json) => _$SupportSocketAuthDataFromJson(json);
  Map<String, dynamic> toJson() => _$SupportSocketAuthDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class MarkSupportReadResModel {
  final bool? success;
  final String? message;
  final int? marked;

  MarkSupportReadResModel({this.success, this.message, this.marked});

  factory MarkSupportReadResModel.fromJson(Map<String, dynamic> json) => _$MarkSupportReadResModelFromJson(json);
  Map<String, dynamic> toJson() => _$MarkSupportReadResModelToJson(this);
}