// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_licence_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerLicenceResModel _$CustomerLicenceResModelFromJson(
        Map<String, dynamic> json) =>
    CustomerLicenceResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : CustomerLicenceData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CustomerLicenceResModelToJson(
        CustomerLicenceResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

CustomerLicenceData _$CustomerLicenceDataFromJson(Map<String, dynamic> json) =>
    CustomerLicenceData(
      companyName: json['companyName'] as String?,
      licence: json['licence'] == null
          ? null
          : LicenceDetailModel.fromJson(
              json['licence'] as Map<String, dynamic>),
      insurance: (json['insurance'] as List<dynamic>?)
          ?.map((e) => InsuranceDetailModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      certificateUrl: json['certificateUrl'] as String?,
      disclaimer: json['disclaimer'] as String?,
    );

Map<String, dynamic> _$CustomerLicenceDataToJson(
        CustomerLicenceData instance) =>
    <String, dynamic>{
      'companyName': instance.companyName,
      'licence': instance.licence?.toJson(),
      'insurance': instance.insurance?.map((e) => e.toJson()).toList(),
      'certificateUrl': instance.certificateUrl,
      'disclaimer': instance.disclaimer,
    };

LicenceDetailModel _$LicenceDetailModelFromJson(Map<String, dynamic> json) =>
    LicenceDetailModel(
      number: json['number'] as String?,
      type: json['type'] as String?,
      issuedBy: json['issuedBy'] as String?,
      expiresAt: json['expiresAt'] as String?,
      expired: json['expired'] as bool?,
      status: json['status'] as String?,
      verifyUrl: json['verifyUrl'] as String?,
    );

Map<String, dynamic> _$LicenceDetailModelToJson(LicenceDetailModel instance) =>
    <String, dynamic>{
      'number': instance.number,
      'type': instance.type,
      'issuedBy': instance.issuedBy,
      'expiresAt': instance.expiresAt,
      'expired': instance.expired,
      'status': instance.status,
      'verifyUrl': instance.verifyUrl,
    };

InsuranceDetailModel _$InsuranceDetailModelFromJson(
        Map<String, dynamic> json) =>
    InsuranceDetailModel(
      kind: json['kind'] as String?,
      insurer: json['insurer'] as String?,
      coverage: json['coverage'] as String?,
      expiresAt: json['expiresAt'] as String?,
      expired: json['expired'] as bool?,
    );

Map<String, dynamic> _$InsuranceDetailModelToJson(
        InsuranceDetailModel instance) =>
    <String, dynamic>{
      'kind': instance.kind,
      'insurer': instance.insurer,
      'coverage': instance.coverage,
      'expiresAt': instance.expiresAt,
      'expired': instance.expired,
    };
