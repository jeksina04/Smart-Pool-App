// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'help_and_support_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HelpAndSupportResModel _$HelpAndSupportResModelFromJson(
        Map<String, dynamic> json) =>
    HelpAndSupportResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : HelpAndSupportData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$HelpAndSupportResModelToJson(
        HelpAndSupportResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

HelpAndSupportData _$HelpAndSupportDataFromJson(Map<String, dynamic> json) =>
    HelpAndSupportData(
      companyContact: json['companyContact'] == null
          ? null
          : HelpCompanyContactModel.fromJson(
              json['companyContact'] as Map<String, dynamic>),
      faqs: (json['faqs'] as List<dynamic>?)
          ?.map((e) => HelpFaqModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$HelpAndSupportDataToJson(HelpAndSupportData instance) =>
    <String, dynamic>{
      'companyContact': instance.companyContact?.toJson(),
      'faqs': instance.faqs?.map((e) => e.toJson()).toList(),
    };

HelpCompanyContactModel _$HelpCompanyContactModelFromJson(
        Map<String, dynamic> json) =>
    HelpCompanyContactModel(
      companyName: json['companyName'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      address: json['address'] as String?,
      licenseNumber: json['licenseNumber'] as String?,
    );

Map<String, dynamic> _$HelpCompanyContactModelToJson(
        HelpCompanyContactModel instance) =>
    <String, dynamic>{
      'companyName': instance.companyName,
      'phone': instance.phone,
      'email': instance.email,
      'address': instance.address,
      'licenseNumber': instance.licenseNumber,
    };

HelpFaqModel _$HelpFaqModelFromJson(Map<String, dynamic> json) => HelpFaqModel(
      id: json['id'] as String?,
      question: json['question'] as String?,
      answer: json['answer'] as String?,
    );

Map<String, dynamic> _$HelpFaqModelToJson(HelpFaqModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'question': instance.question,
      'answer': instance.answer,
    };
