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