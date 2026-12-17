// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'support_report_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SupportReportOptionsResModel _$SupportReportOptionsResModelFromJson(
        Map<String, dynamic> json) =>
    SupportReportOptionsResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : SupportReportOptionsData.fromJson(
              json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SupportReportOptionsResModelToJson(
        SupportReportOptionsResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

SupportReportOptionsData _$SupportReportOptionsDataFromJson(
        Map<String, dynamic> json) =>
    SupportReportOptionsData(
      companyName: json['companyName'] as String?,
      officePhone: json['officePhone'] as String?,
      topics: (json['topics'] as List<dynamic>?)
          ?.map((e) => SupportTopicModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$SupportReportOptionsDataToJson(
        SupportReportOptionsData instance) =>
    <String, dynamic>{
      'companyName': instance.companyName,
      'officePhone': instance.officePhone,
      'topics': instance.topics?.map((e) => e.toJson()).toList(),
    };

SupportTopicModel _$SupportTopicModelFromJson(Map<String, dynamic> json) =>
    SupportTopicModel(
      key: json['key'] as String?,
      label: json['label'] as String?,
    );

Map<String, dynamic> _$SupportTopicModelToJson(SupportTopicModel instance) =>
    <String, dynamic>{
      'key': instance.key,
      'label': instance.label,
    };

CreateSupportReportResModel _$CreateSupportReportResModelFromJson(
        Map<String, dynamic> json) =>
    CreateSupportReportResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : SupportReportData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CreateSupportReportResModelToJson(
        CreateSupportReportResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

SupportReportData _$SupportReportDataFromJson(Map<String, dynamic> json) =>
    SupportReportData(
      id: json['id'] as String?,
      status: json['status'] as String?,
      message: json['message'] as String?,
      urgentNote: json['urgentNote'] as String?,
    );

Map<String, dynamic> _$SupportReportDataToJson(SupportReportData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'message': instance.message,
      'urgentNote': instance.urgentNote,
    };
