// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationPreferencesResModel _$NotificationPreferencesResModelFromJson(
        Map<String, dynamic> json) =>
    NotificationPreferencesResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : NotificationPreferencesData.fromJson(
              json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$NotificationPreferencesResModelToJson(
        NotificationPreferencesResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

NotificationPreferencesData _$NotificationPreferencesDataFromJson(
        Map<String, dynamic> json) =>
    NotificationPreferencesData(
      message: json['message'] as String?,
      preferences: json['preferences'] == null
          ? null
          : NotificationPreferencesModel.fromJson(
              json['preferences'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$NotificationPreferencesDataToJson(
        NotificationPreferencesData instance) =>
    <String, dynamic>{
      'message': instance.message,
      'preferences': instance.preferences?.toJson(),
    };

NotificationPreferencesModel _$NotificationPreferencesModelFromJson(
        Map<String, dynamic> json) =>
    NotificationPreferencesModel(
      visitReminders: json['visitReminders'] as bool?,
      technicianOnTheWay: json['technicianOnTheWay'] as bool?,
      invoicesAndPayments: json['invoicesAndPayments'] as bool?,
      emailNotifications: json['emailNotifications'] as bool?,
      smsNotifications: json['smsNotifications'] as bool?,
      visitReports: json['visitReports'] as bool?,
      marketing: json['marketing'] as bool?,
    );

Map<String, dynamic> _$NotificationPreferencesModelToJson(
        NotificationPreferencesModel instance) =>
    <String, dynamic>{
      'visitReminders': instance.visitReminders,
      'technicianOnTheWay': instance.technicianOnTheWay,
      'invoicesAndPayments': instance.invoicesAndPayments,
      'emailNotifications': instance.emailNotifications,
      'smsNotifications': instance.smsNotifications,
      'visitReports': instance.visitReports,
      'marketing': instance.marketing,
    };

ReportEmailsResModel _$ReportEmailsResModelFromJson(
        Map<String, dynamic> json) =>
    ReportEmailsResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : ReportEmailsData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ReportEmailsResModelToJson(
        ReportEmailsResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

ReportEmailsData _$ReportEmailsDataFromJson(Map<String, dynamic> json) =>
    ReportEmailsData(
      customerId: json['customerId'] as String?,
      primaryEmail: json['primaryEmail'] as String?,
      sendReports: json['sendReports'] as bool?,
      extraEmails: (json['extraEmails'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$ReportEmailsDataToJson(ReportEmailsData instance) =>
    <String, dynamic>{
      'customerId': instance.customerId,
      'primaryEmail': instance.primaryEmail,
      'sendReports': instance.sendReports,
      'extraEmails': instance.extraEmails,
    };

SaveAvatarResModel _$SaveAvatarResModelFromJson(Map<String, dynamic> json) =>
    SaveAvatarResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : SaveAvatarData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SaveAvatarResModelToJson(SaveAvatarResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

SaveAvatarData _$SaveAvatarDataFromJson(Map<String, dynamic> json) =>
    SaveAvatarData(
      avatarUrl: json['avatarUrl'] as String?,
    );

Map<String, dynamic> _$SaveAvatarDataToJson(SaveAvatarData instance) =>
    <String, dynamic>{
      'avatarUrl': instance.avatarUrl,
    };
