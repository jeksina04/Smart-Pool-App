// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ServiceRequestOptionsResModel _$ServiceRequestOptionsResModelFromJson(
        Map<String, dynamic> json) =>
    ServiceRequestOptionsResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : ServiceRequestOptionsData.fromJson(
              json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ServiceRequestOptionsResModelToJson(
        ServiceRequestOptionsResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

ServiceRequestOptionsData _$ServiceRequestOptionsDataFromJson(
        Map<String, dynamic> json) =>
    ServiceRequestOptionsData(
      serviceTypes: (json['serviceTypes'] as List<dynamic>?)
              ?.map(
                  (e) => ServiceTypeOption.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      defaultServiceType: json['defaultServiceType'] as String?,
      serviceTypeNote: json['serviceTypeNote'] as String?,
      companyName: json['companyName'] as String?,
    );

Map<String, dynamic> _$ServiceRequestOptionsDataToJson(
        ServiceRequestOptionsData instance) =>
    <String, dynamic>{
      'serviceTypes': instance.serviceTypes.map((e) => e.toJson()).toList(),
      'defaultServiceType': instance.defaultServiceType,
      'serviceTypeNote': instance.serviceTypeNote,
      'companyName': instance.companyName,
    };

ServiceTypeOption _$ServiceTypeOptionFromJson(Map<String, dynamic> json) =>
    ServiceTypeOption(
      key: json['key'] as String?,
      label: json['label'] as String?,
      kind: json['kind'] as String?,
      serviceType: json['serviceType'] as String?,
      quotedFirst: json['quotedFirst'] as bool? ?? false,
      addOnId: json['addOnId'] as String?,
    );

Map<String, dynamic> _$ServiceTypeOptionToJson(ServiceTypeOption instance) =>
    <String, dynamic>{
      'key': instance.key,
      'label': instance.label,
      'kind': instance.kind,
      'serviceType': instance.serviceType,
      'quotedFirst': instance.quotedFirst,
      'addOnId': instance.addOnId,
    };

UploadUrlResModel _$UploadUrlResModelFromJson(Map<String, dynamic> json) =>
    UploadUrlResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : UploadUrlData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$UploadUrlResModelToJson(UploadUrlResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

UploadUrlData _$UploadUrlDataFromJson(Map<String, dynamic> json) =>
    UploadUrlData(
      storageKey: json['storageKey'] as String?,
      uploadUrl: json['uploadUrl'] as String?,
      method: json['method'] as String?,
    );

Map<String, dynamic> _$UploadUrlDataToJson(UploadUrlData instance) =>
    <String, dynamic>{
      'storageKey': instance.storageKey,
      'uploadUrl': instance.uploadUrl,
      'method': instance.method,
    };

ServiceRequestResModel _$ServiceRequestResModelFromJson(
        Map<String, dynamic> json) =>
    ServiceRequestResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : ServiceRequestData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ServiceRequestResModelToJson(
        ServiceRequestResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

ServiceRequestData _$ServiceRequestDataFromJson(Map<String, dynamic> json) =>
    ServiceRequestData(
      message: json['message'] as String?,
      kind: json['kind'] as String?,
      supportThreadOpened: json['supportThreadOpened'] as bool? ?? false,
      workOrderId: json['workOrderId'] as String?,
      workOrderNumber: json['workOrderNumber'] as String?,
      serviceType: json['serviceType'] as String?,
      preferredDate: json['preferredDate'] as String?,
      photos: (json['photos'] as num?)?.toInt() ?? 0,
      status: json['status'] as String?,
    );

Map<String, dynamic> _$ServiceRequestDataToJson(ServiceRequestData instance) =>
    <String, dynamic>{
      'message': instance.message,
      'kind': instance.kind,
      'supportThreadOpened': instance.supportThreadOpened,
      'workOrderId': instance.workOrderId,
      'workOrderNumber': instance.workOrderNumber,
      'serviceType': instance.serviceType,
      'preferredDate': instance.preferredDate,
      'photos': instance.photos,
      'status': instance.status,
    };
