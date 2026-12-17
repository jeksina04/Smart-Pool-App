// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'support_report_model.g.dart';

@JsonSerializable(explicitToJson: true)
class SupportReportOptionsResModel {
  final bool? success;
  final String? message;
  final SupportReportOptionsData? data;

  SupportReportOptionsResModel({this.success, this.message, this.data});

  factory SupportReportOptionsResModel.fromJson(Map<String, dynamic> json) => _$SupportReportOptionsResModelFromJson(json);
  Map<String, dynamic> toJson() => _$SupportReportOptionsResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class SupportReportOptionsData {
  final String? companyName;
  final String? officePhone;
  final List<SupportTopicModel>? topics;

  SupportReportOptionsData({this.companyName, this.officePhone, this.topics});

  factory SupportReportOptionsData.fromJson(Map<String, dynamic> json) => _$SupportReportOptionsDataFromJson(json);
  Map<String, dynamic> toJson() => _$SupportReportOptionsDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class SupportTopicModel {
  final String? key;
  final String? label;

  SupportTopicModel({this.key, this.label});

  factory SupportTopicModel.fromJson(Map<String, dynamic> json) => _$SupportTopicModelFromJson(json);
  Map<String, dynamic> toJson() => _$SupportTopicModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CreateSupportReportResModel {
  final bool? success;
  final String? message;
  final SupportReportData? data;

  CreateSupportReportResModel({this.success, this.message, this.data});

  factory CreateSupportReportResModel.fromJson(Map<String, dynamic> json) => _$CreateSupportReportResModelFromJson(json);
  Map<String, dynamic> toJson() => _$CreateSupportReportResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class SupportReportData {
  final String? id;
  final String? status;
  final String? message;
  final String? urgentNote;

  SupportReportData({this.id, this.status, this.message, this.urgentNote});

  factory SupportReportData.fromJson(Map<String, dynamic> json) => _$SupportReportDataFromJson(json);
  Map<String, dynamic> toJson() => _$SupportReportDataToJson(this);
}