// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// dart run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'delete_account_model.g.dart';

@JsonSerializable(explicitToJson: true)
class DeleteAccountResModel {
  final bool? success;
  final String? message;
  final DeleteAccountData? data;

  DeleteAccountResModel({this.success, this.message, this.data});

  factory DeleteAccountResModel.fromJson(Map<String, dynamic> json) =>
      _$DeleteAccountResModelFromJson(json);

  Map<String, dynamic> toJson() => _$DeleteAccountResModelToJson(this);
}

@JsonSerializable()
class DeleteAccountData {
  final String? message;
  final String? status;

  DeleteAccountData({this.message, this.status});

  factory DeleteAccountData.fromJson(Map<String, dynamic> json) =>
      _$DeleteAccountDataFromJson(json);

  Map<String, dynamic> toJson() => _$DeleteAccountDataToJson(this);
}