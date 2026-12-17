// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'service_request_model.g.dart';

@JsonSerializable(explicitToJson: true)
class ServiceRequestOptionsResModel {
  final bool? success;
  final String? message;
  final ServiceRequestOptionsData? data;

  ServiceRequestOptionsResModel({this.success, this.message, this.data});

  factory ServiceRequestOptionsResModel.fromJson(Map<String, dynamic> json) => _$ServiceRequestOptionsResModelFromJson(json);
  Map<String, dynamic> toJson() => _$ServiceRequestOptionsResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ServiceRequestOptionsData {
  final List<ServiceTypeOption> serviceTypes;
  final String? defaultServiceType;
  final String? serviceTypeNote;
  final String? companyName;

  ServiceRequestOptionsData({
    this.serviceTypes = const [],
    this.defaultServiceType,
    this.serviceTypeNote,
    this.companyName,
  });

  factory ServiceRequestOptionsData.fromJson(Map<String, dynamic> json) => _$ServiceRequestOptionsDataFromJson(json);
  Map<String, dynamic> toJson() => _$ServiceRequestOptionsDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ServiceTypeOption {
  final String? key;
  final String? label;
  final String? kind;
  final String? serviceType;
  final bool quotedFirst;
  final String? addOnId;

  ServiceTypeOption({
    this.key,
    this.label,
    this.kind,
    this.serviceType,
    this.quotedFirst = false,
    this.addOnId,
  });

  factory ServiceTypeOption.fromJson(Map<String, dynamic> json) => _$ServiceTypeOptionFromJson(json);
  Map<String, dynamic> toJson() => _$ServiceTypeOptionToJson(this);
}

@JsonSerializable(explicitToJson: true)
class UploadUrlResModel {
  final bool? success;
  final String? message;
  final UploadUrlData? data;

  UploadUrlResModel({this.success, this.message, this.data});

  factory UploadUrlResModel.fromJson(Map<String, dynamic> json) => _$UploadUrlResModelFromJson(json);
  Map<String, dynamic> toJson() => _$UploadUrlResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class UploadUrlData {
  final String? storageKey;
  final String? uploadUrl;
  final String? method;

  UploadUrlData({this.storageKey, this.uploadUrl, this.method});

  factory UploadUrlData.fromJson(Map<String, dynamic> json) => _$UploadUrlDataFromJson(json);
  Map<String, dynamic> toJson() => _$UploadUrlDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ServiceRequestResModel {
  final bool? success;
  final String? message;
  final ServiceRequestData? data;

  ServiceRequestResModel({this.success, this.message, this.data});

  factory ServiceRequestResModel.fromJson(Map<String, dynamic> json) => _$ServiceRequestResModelFromJson(json);
  Map<String, dynamic> toJson() => _$ServiceRequestResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ServiceRequestData {
  final String? message;
  final String? kind;
  final bool supportThreadOpened;
  final String? workOrderId;
  final String? workOrderNumber;
  final String? serviceType;
  final String? preferredDate;
  final int photos;
  final String? status;

  ServiceRequestData({
    this.message,
    this.kind,
    this.supportThreadOpened = false,
    this.workOrderId,
    this.workOrderNumber,
    this.serviceType,
    this.preferredDate,
    this.photos = 0,
    this.status,
  });

  factory ServiceRequestData.fromJson(Map<String, dynamic> json) => _$ServiceRequestDataFromJson(json);
  Map<String, dynamic> toJson() => _$ServiceRequestDataToJson(this);
}