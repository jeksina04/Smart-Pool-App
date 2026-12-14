// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'switch_company_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SwitchCompanyResModel _$SwitchCompanyResModelFromJson(
        Map<String, dynamic> json) =>
    SwitchCompanyResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : SwitchCompanyData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SwitchCompanyResModelToJson(
        SwitchCompanyResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

SwitchCompanyData _$SwitchCompanyDataFromJson(Map<String, dynamic> json) =>
    SwitchCompanyData(
      accessToken: json['accessToken'] as String?,
      membershipId: json['membershipId'] as String?,
      homeScreen: json['homeScreen'] as String?,
      activeCompany: json['activeCompany'] == null
          ? null
          : SwitchActiveCompanyModel.fromJson(
              json['activeCompany'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SwitchCompanyDataToJson(SwitchCompanyData instance) =>
    <String, dynamic>{
      'accessToken': instance.accessToken,
      'membershipId': instance.membershipId,
      'homeScreen': instance.homeScreen,
      'activeCompany': instance.activeCompany?.toJson(),
    };

SwitchActiveCompanyModel _$SwitchActiveCompanyModelFromJson(
        Map<String, dynamic> json) =>
    SwitchActiveCompanyModel(
      id: json['id'] as String?,
      tradingName: json['tradingName'] as String?,
      slug: json['slug'] as String?,
      logoUrl: json['logoUrl'] as String?,
      status: json['status'] as String?,
      membershipType: json['membershipType'] as String?,
      membershipId: json['membershipId'] as String?,
    );

Map<String, dynamic> _$SwitchActiveCompanyModelToJson(
        SwitchActiveCompanyModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tradingName': instance.tradingName,
      'slug': instance.slug,
      'logoUrl': instance.logoUrl,
      'status': instance.status,
      'membershipType': instance.membershipType,
      'membershipId': instance.membershipId,
    };
