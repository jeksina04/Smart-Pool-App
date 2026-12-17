// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_notification_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationResModel _$NotificationResModelFromJson(
        Map<String, dynamic> json) =>
    NotificationResModel(
      success: json['success'] as bool?,
      data: json['data'] == null
          ? null
          : NotificationData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$NotificationResModelToJson(
        NotificationResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'data': instance.data?.toJson(),
    };

NotificationData _$NotificationDataFromJson(Map<String, dynamic> json) =>
    NotificationData(
      unreadCount: (json['unreadCount'] as num?)?.toInt(),
      readThrough: json['readThrough'] as String?,
      items: (json['items'] as List<dynamic>?)
          ?.map(
              (e) => NotificationItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$NotificationDataToJson(NotificationData instance) =>
    <String, dynamic>{
      'unreadCount': instance.unreadCount,
      'readThrough': instance.readThrough,
      'items': instance.items?.map((e) => e.toJson()).toList(),
    };

NotificationItemModel _$NotificationItemModelFromJson(
        Map<String, dynamic> json) =>
    NotificationItemModel(
      id: json['id'] as String?,
      type: json['type'] as String?,
      title: json['title'] as String?,
      body: json['body'] as String?,
      createdAt: json['createdAt'] as String?,
      target: json['target'] == null
          ? null
          : NotificationTargetModel.fromJson(
              json['target'] as Map<String, dynamic>),
      read: json['read'] as bool?,
    );

Map<String, dynamic> _$NotificationItemModelToJson(
        NotificationItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'title': instance.title,
      'body': instance.body,
      'createdAt': instance.createdAt,
      'target': instance.target?.toJson(),
      'read': instance.read,
    };

NotificationTargetModel _$NotificationTargetModelFromJson(
        Map<String, dynamic> json) =>
    NotificationTargetModel(
      screen: json['screen'] as String?,
      id: json['id'] as String?,
    );

Map<String, dynamic> _$NotificationTargetModelToJson(
        NotificationTargetModel instance) =>
    <String, dynamic>{
      'screen': instance.screen,
      'id': instance.id,
    };
