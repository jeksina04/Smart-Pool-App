// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'help_and_support_model.g.dart';

@JsonSerializable(explicitToJson: true)
class HelpAndSupportResModel {
  final bool? success;
  final String? message;
  final HelpAndSupportData? data;

  HelpAndSupportResModel({
    this.success,
    this.message,
    this.data,
  });

  factory HelpAndSupportResModel.fromJson(
      Map<String, dynamic> json,
      ) =>
      _$HelpAndSupportResModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$HelpAndSupportResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class HelpAndSupportData {
  final HelpCompanyContactModel? companyContact;
  final List<HelpFaqModel>? faqs;

  HelpAndSupportData({
    this.companyContact,
    this.faqs,
  });

  factory HelpAndSupportData.fromJson(
      Map<String, dynamic> json,
      ) =>
      _$HelpAndSupportDataFromJson(json);

  Map<String, dynamic> toJson() =>
      _$HelpAndSupportDataToJson(this);
}

@JsonSerializable()
class HelpCompanyContactModel {
  final String? companyName;
  final String? phone;
  final String? email;
  final String? address;
  final String? licenseNumber;

  HelpCompanyContactModel({
    this.companyName,
    this.phone,
    this.email,
    this.address,
    this.licenseNumber,
  });

  factory HelpCompanyContactModel.fromJson(
      Map<String, dynamic> json,
      ) =>
      _$HelpCompanyContactModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$HelpCompanyContactModelToJson(this);
}

@JsonSerializable()
class HelpFaqModel {
  final String? id;
  final String? question;
  final String? answer;

  HelpFaqModel({
    this.id,
    this.question,
    this.answer,
  });

  factory HelpFaqModel.fromJson(
      Map<String, dynamic> json,
      ) =>
      _$HelpFaqModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$HelpFaqModelToJson(this);
}
