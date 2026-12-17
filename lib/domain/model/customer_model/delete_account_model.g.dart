// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_account_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeleteAccountResModel _$DeleteAccountResModelFromJson(
        Map<String, dynamic> json) =>
    DeleteAccountResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : DeleteAccountData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$DeleteAccountResModelToJson(
        DeleteAccountResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

DeleteAccountData _$DeleteAccountDataFromJson(Map<String, dynamic> json) =>
    DeleteAccountData(
      message: json['message'] as String?,
      status: json['status'] as String?,
    );

Map<String, dynamic> _$DeleteAccountDataToJson(DeleteAccountData instance) =>
    <String, dynamic>{
      'message': instance.message,
      'status': instance.status,
    };
