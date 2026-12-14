// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'customer_notification_model.g.dart';

@JsonSerializable(explicitToJson: true)
class NotificationResModel {
  final bool? success;
  final NotificationData? data;

  NotificationResModel({this.success, this.data});

  factory NotificationResModel.fromJson(Map<String, dynamic> json) => _$NotificationResModelFromJson(json);
  Map<String, dynamic> toJson() => _$NotificationResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class NotificationData {
  final int? unreadCount;
  final String? readThrough;
  final List<NotificationItemModel>? items;

  NotificationData({this.unreadCount, this.readThrough, this.items});

  factory NotificationData.fromJson(Map<String, dynamic> json) => _$NotificationDataFromJson(json);
  Map<String, dynamic> toJson() => _$NotificationDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class NotificationItemModel {
  final String? id;
  final String? type;
  final String? title;
  final String? body;
  final String? createdAt;
  final NotificationTargetModel? target;
  final bool? read;

  NotificationItemModel({this.id, this.type, this.title, this.body, this.createdAt, this.target, this.read});

  factory NotificationItemModel.fromJson(Map<String, dynamic> json) => _$NotificationItemModelFromJson(json);
  Map<String, dynamic> toJson() => _$NotificationItemModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class NotificationTargetModel {
  final String? screen;
  final String? id;

  NotificationTargetModel({this.screen, this.id});

  factory NotificationTargetModel.fromJson(Map<String, dynamic> json) => _$NotificationTargetModelFromJson(json);
  Map<String, dynamic> toJson() => _$NotificationTargetModelToJson(this);
}

/*class NotificationResModel {
  final bool? success;
  final NotificationData? data;

  NotificationResModel({this.success, this.data});

  factory NotificationResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return NotificationResModel();
    return NotificationResModel(
      success: json['success'] as bool?,
      data: json['data'] != null ? NotificationData.fromJson(json['data']) : null,
    );
  }
}

class NotificationData {
  final int? unreadCount;
  final String? readThrough;
  final List<NotificationItemModel>? items;

  NotificationData({this.unreadCount, this.readThrough, this.items});

  factory NotificationData.fromJson(Map<String, dynamic> json) => NotificationData(
    unreadCount: json['unreadCount'] as int?,
    readThrough: json['readThrough'] as String?,
    items: json['items'] != null
        ? (json['items'] as List).map((i) => NotificationItemModel.fromJson(i)).toList()
        : [],
  );
}

class NotificationItemModel {
  final String? id;
  final String? type;
  final String? title;
  final String? body;
  final String? createdAt;
  final NotificationTargetModel? target;
  final bool? read;

  NotificationItemModel({this.id, this.type, this.title, this.body, this.createdAt, this.target, this.read});

  factory NotificationItemModel.fromJson(Map<String, dynamic> json) => NotificationItemModel(
    id: json['id']?.toString(),
    type: json['type'] as String?,
    title: json['title'] as String?,
    body: json['body'] as String?,
    createdAt: json['createdAt'] as String?,
    target: json['target'] != null ? NotificationTargetModel.fromJson(json['target']) : null,
    read: json['read'] as bool?,
  );
}

class NotificationTargetModel {
  final String? screen;
  final String? id;

  NotificationTargetModel({this.screen, this.id});

  factory NotificationTargetModel.fromJson(Map<String, dynamic> json) => NotificationTargetModel(
    screen: json['screen'] as String?,
    id: json['id']?.toString(),
  );
}*/