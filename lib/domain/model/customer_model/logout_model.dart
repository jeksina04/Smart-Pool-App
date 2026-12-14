// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'logout_model.g.dart';

@JsonSerializable(explicitToJson: true)
class LogoutResModel {
  final bool? success;
  final String? message;

  LogoutResModel({this.success, this.message});

  factory LogoutResModel.fromJson(Map<String, dynamic> json) => _$LogoutResModelFromJson(json);
  Map<String, dynamic> toJson() => _$LogoutResModelToJson(this);
}

/*class LogoutResModel {
  final bool? success;
  final String? message;

  LogoutResModel({this.success, this.message});

  factory LogoutResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return LogoutResModel();
    return LogoutResModel(
      success: json['success'] as bool?,
      message: json['message'] as String? ??
          (json['data'] is Map ? json['data']['message'] as String? : null),
    );
  }
}*/