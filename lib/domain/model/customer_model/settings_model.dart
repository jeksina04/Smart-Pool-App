// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// dart run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'settings_model.g.dart';

@JsonSerializable(explicitToJson: true)
class NotificationPreferencesResModel {
  final bool? success;
  final String? message;
  final NotificationPreferencesData? data;

  NotificationPreferencesResModel({this.success, this.message, this.data});

  factory NotificationPreferencesResModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationPreferencesResModelFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationPreferencesResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class NotificationPreferencesData {
  final String? message;
  final NotificationPreferencesModel? preferences;

  NotificationPreferencesData({this.message, this.preferences});

  factory NotificationPreferencesData.fromJson(Map<String, dynamic> json) =>
      _$NotificationPreferencesDataFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationPreferencesDataToJson(this);
}

@JsonSerializable()
class NotificationPreferencesModel {
  final bool? visitReminders;
  final bool? technicianOnTheWay;
  final bool? invoicesAndPayments;
  final bool? emailNotifications;
  final bool? smsNotifications;
  final bool? visitReports;
  final bool? marketing;

  NotificationPreferencesModel({
    this.visitReminders,
    this.technicianOnTheWay,
    this.invoicesAndPayments,
    this.emailNotifications,
    this.smsNotifications,
    this.visitReports,
    this.marketing,
  });

  factory NotificationPreferencesModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationPreferencesModelFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationPreferencesModelToJson(this);

  NotificationPreferencesModel copyWith({
    bool? visitReminders,
    bool? technicianOnTheWay,
    bool? invoicesAndPayments,
    bool? emailNotifications,
    bool? smsNotifications,
    bool? visitReports,
    bool? marketing,
  }) {
    return NotificationPreferencesModel(
      visitReminders: visitReminders ?? this.visitReminders,
      technicianOnTheWay: technicianOnTheWay ?? this.technicianOnTheWay,
      invoicesAndPayments: invoicesAndPayments ?? this.invoicesAndPayments,
      emailNotifications: emailNotifications ?? this.emailNotifications,
      smsNotifications: smsNotifications ?? this.smsNotifications,
      visitReports: visitReports ?? this.visitReports,
      marketing: marketing ?? this.marketing,
    );
  }
}

@JsonSerializable(explicitToJson: true)
class ReportEmailsResModel {
  final bool? success;
  final String? message;
  final ReportEmailsData? data;

  ReportEmailsResModel({this.success, this.message, this.data});

  factory ReportEmailsResModel.fromJson(Map<String, dynamic> json) =>
      _$ReportEmailsResModelFromJson(json);

  Map<String, dynamic> toJson() => _$ReportEmailsResModelToJson(this);
}

@JsonSerializable()
class ReportEmailsData {
  final String? customerId;
  final String? primaryEmail;
  final bool? sendReports;
  final List<String>? extraEmails;

  ReportEmailsData({
    this.customerId,
    this.primaryEmail,
    this.sendReports,
    this.extraEmails,
  });

  factory ReportEmailsData.fromJson(Map<String, dynamic> json) =>
      _$ReportEmailsDataFromJson(json);

  Map<String, dynamic> toJson() => _$ReportEmailsDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class SaveAvatarResModel {
  final bool? success;
  final String? message;
  final SaveAvatarData? data;

  SaveAvatarResModel({this.success, this.message, this.data});

  factory SaveAvatarResModel.fromJson(Map<String, dynamic> json) =>
      _$SaveAvatarResModelFromJson(json);

  Map<String, dynamic> toJson() => _$SaveAvatarResModelToJson(this);
}

@JsonSerializable()
class SaveAvatarData {
  final String? avatarUrl;

  SaveAvatarData({this.avatarUrl});

  factory SaveAvatarData.fromJson(Map<String, dynamic> json) =>
      _$SaveAvatarDataFromJson(json);

  Map<String, dynamic> toJson() => _$SaveAvatarDataToJson(this);
}