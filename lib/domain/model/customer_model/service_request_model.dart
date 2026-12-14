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

/*class ServiceRequestOptionsResModel {
  final bool? success;
  final String? message;
  final ServiceRequestOptionsData? data;

  ServiceRequestOptionsResModel({this.success, this.message, this.data});

  factory ServiceRequestOptionsResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return ServiceRequestOptionsResModel();
    return ServiceRequestOptionsResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null ? ServiceRequestOptionsData.fromJson(json['data']) : null,
    );
  }
}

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

  factory ServiceRequestOptionsData.fromJson(Map<String, dynamic> json) {
    return ServiceRequestOptionsData(
      serviceTypes: json['serviceTypes'] != null
          ? (json['serviceTypes'] as List).map((i) => ServiceTypeOption.fromJson(i)).toList()
          : [],
      defaultServiceType: json['defaultServiceType'] as String?,
      serviceTypeNote: json['serviceTypeNote'] as String?,
      companyName: json['companyName'] as String?,
    );
  }
}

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

  factory ServiceTypeOption.fromJson(Map<String, dynamic> json) {
    return ServiceTypeOption(
      key: json['key'] as String?,
      label: json['label'] as String?,
      kind: json['kind'] as String?,
      serviceType: json['serviceType'] as String?,
      quotedFirst: json['quotedFirst'] as bool? ?? false,
      addOnId: json['addOnId']?.toString(),
    );
  }
}

class UploadUrlResModel {
  final bool? success;
  final String? message;
  final UploadUrlData? data;

  UploadUrlResModel({this.success, this.message, this.data});

  factory UploadUrlResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return UploadUrlResModel();
    return UploadUrlResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null ? UploadUrlData.fromJson(json['data']) : null,
    );
  }
}

class UploadUrlData {
  final String? storageKey;
  final String? uploadUrl;
  final String? method;

  UploadUrlData({this.storageKey, this.uploadUrl, this.method});

  factory UploadUrlData.fromJson(Map<String, dynamic> json) {
    return UploadUrlData(
      storageKey: json['storageKey'] as String?,
      uploadUrl: json['uploadUrl'] as String?,
      method: json['method'] as String?,
    );
  }
}

class ServiceRequestResModel {
  final bool? success;
  final String? message;
  final ServiceRequestData? data;

  ServiceRequestResModel({this.success, this.message, this.data});

  factory ServiceRequestResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return ServiceRequestResModel();
    return ServiceRequestResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null ? ServiceRequestData.fromJson(json['data']) : null,
    );
  }
}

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

  factory ServiceRequestData.fromJson(Map<String, dynamic> json) {
    return ServiceRequestData(
      message: json['message'] as String?,
      kind: json['kind'] as String?,
      supportThreadOpened: json['supportThreadOpened'] as bool? ?? false,
      workOrderId: json['workOrderId']?.toString(),
      workOrderNumber: json['workOrderNumber']?.toString(),
      serviceType: json['serviceType'] as String?,
      preferredDate: json['preferredDate'] as String?,
      photos: json['photos'] as int? ?? 0,
      status: json['status'] as String?,
    );
  }
}*/