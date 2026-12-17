// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'support_chat_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SupportMessagesResModel _$SupportMessagesResModelFromJson(
        Map<String, dynamic> json) =>
    SupportMessagesResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : SupportMessagesData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SupportMessagesResModelToJson(
        SupportMessagesResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

SupportMessagesData _$SupportMessagesDataFromJson(Map<String, dynamic> json) =>
    SupportMessagesData(
      items: (json['items'] as List<dynamic>?)
          ?.map((e) =>
              SupportMessageItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextCursor: json['nextCursor'] as String?,
      status: json['status'] as String?,
    );

Map<String, dynamic> _$SupportMessagesDataToJson(
        SupportMessagesData instance) =>
    <String, dynamic>{
      'items': instance.items?.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
      'status': instance.status,
    };

SupportMessageItemModel _$SupportMessageItemModelFromJson(
        Map<String, dynamic> json) =>
    SupportMessageItemModel(
      id: json['id'] as String?,
      customerId: json['customerId'] as String?,
      sender: json['sender'] as String?,
      automated: json['automated'] as bool?,
      body: json['body'] as String?,
      attachmentMediaId: json['attachmentMediaId'] as String?,
      attachmentUrl: json['attachmentUrl'] as String?,
      sentAt: json['sentAt'] as String?,
      readAt: json['readAt'] as String?,
    );

Map<String, dynamic> _$SupportMessageItemModelToJson(
        SupportMessageItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'customerId': instance.customerId,
      'sender': instance.sender,
      'automated': instance.automated,
      'body': instance.body,
      'attachmentMediaId': instance.attachmentMediaId,
      'attachmentUrl': instance.attachmentUrl,
      'sentAt': instance.sentAt,
      'readAt': instance.readAt,
    };

SendMessageResModel _$SendMessageResModelFromJson(Map<String, dynamic> json) =>
    SendMessageResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : SupportMessageItemModel.fromJson(
              json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SendMessageResModelToJson(
        SendMessageResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

SupportSocketAuthResModel _$SupportSocketAuthResModelFromJson(
        Map<String, dynamic> json) =>
    SupportSocketAuthResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : SupportSocketAuthData.fromJson(
              json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SupportSocketAuthResModelToJson(
        SupportSocketAuthResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

SupportSocketAuthData _$SupportSocketAuthDataFromJson(
        Map<String, dynamic> json) =>
    SupportSocketAuthData(
      rooms:
          (json['rooms'] as List<dynamic>?)?.map((e) => e as String).toList(),
      event: json['event'] as String?,
      expiresAt: (json['expiresAt'] as num?)?.toInt(),
    );

Map<String, dynamic> _$SupportSocketAuthDataToJson(
        SupportSocketAuthData instance) =>
    <String, dynamic>{
      'rooms': instance.rooms,
      'event': instance.event,
      'expiresAt': instance.expiresAt,
    };

MarkSupportReadResModel _$MarkSupportReadResModelFromJson(
        Map<String, dynamic> json) =>
    MarkSupportReadResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      marked: (json['marked'] as num?)?.toInt(),
    );

Map<String, dynamic> _$MarkSupportReadResModelToJson(
        MarkSupportReadResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'marked': instance.marked,
    };
