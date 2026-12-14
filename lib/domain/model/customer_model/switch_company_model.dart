// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'switch_company_model.g.dart';

@JsonSerializable(explicitToJson: true)
class SwitchCompanyResModel {
  final bool? success;
  final String? message;
  final SwitchCompanyData? data;

  SwitchCompanyResModel({this.success, this.message, this.data});

  factory SwitchCompanyResModel.fromJson(Map<String, dynamic> json) => _$SwitchCompanyResModelFromJson(json);
  Map<String, dynamic> toJson() => _$SwitchCompanyResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class SwitchCompanyData {
  final String? accessToken;
  final String? membershipId;
  final String? homeScreen;
  final SwitchActiveCompanyModel? activeCompany;

  SwitchCompanyData({
    this.accessToken,
    this.membershipId,
    this.homeScreen,
    this.activeCompany,
  });

  factory SwitchCompanyData.fromJson(Map<String, dynamic> json) => _$SwitchCompanyDataFromJson(json);
  Map<String, dynamic> toJson() => _$SwitchCompanyDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class SwitchActiveCompanyModel {
  final String? id;
  final String? tradingName;
  final String? slug;
  final String? logoUrl;
  final String? status;
  final String? membershipType;
  final String? membershipId;

  SwitchActiveCompanyModel({
    this.id,
    this.tradingName,
    this.slug,
    this.logoUrl,
    this.status,
    this.membershipType,
    this.membershipId,
  });

  factory SwitchActiveCompanyModel.fromJson(Map<String, dynamic> json) => _$SwitchActiveCompanyModelFromJson(json);
  Map<String, dynamic> toJson() => _$SwitchActiveCompanyModelToJson(this);
}

/*class SwitchCompanyResModel {
  final bool? success;
  final String? message;
  final SwitchCompanyData? data;

  SwitchCompanyResModel({this.success, this.message, this.data});

  factory SwitchCompanyResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return SwitchCompanyResModel();
    return SwitchCompanyResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] is Map<String, dynamic>
          ? SwitchCompanyData.fromJson(json['data'])
          : null,
    );
  }
}

class SwitchCompanyData {
  final String? accessToken;
  final String? membershipId;
  final String? homeScreen;
  final SwitchActiveCompanyModel? activeCompany;

  SwitchCompanyData({
    this.accessToken,
    this.membershipId,
    this.homeScreen,
    this.activeCompany,
  });

  factory SwitchCompanyData.fromJson(Map<String, dynamic> json) => SwitchCompanyData(
    accessToken: json['accessToken'] as String?,
    membershipId: json['membershipId']?.toString(),
    homeScreen: json['homeScreen'] as String?,
    activeCompany: json['activeCompany'] is Map<String, dynamic>
        ? SwitchActiveCompanyModel.fromJson(json['activeCompany'])
        : null,
  );
}

class SwitchActiveCompanyModel {
  final String? id;
  final String? tradingName;
  final String? slug;
  final String? logoUrl;
  final String? status;
  final String? membershipType;
  final String? membershipId;

  SwitchActiveCompanyModel({
    this.id,
    this.tradingName,
    this.slug,
    this.logoUrl,
    this.status,
    this.membershipType,
    this.membershipId,
  });

  factory SwitchActiveCompanyModel.fromJson(Map<String, dynamic> json) =>
      SwitchActiveCompanyModel(
        id: json['id']?.toString(),
        tradingName: json['tradingName'] as String?,
        slug: json['slug'] as String?,
        logoUrl: json['logoUrl'] as String?,
        status: json['status'] as String?,
        membershipType: json['membershipType'] as String?,
        membershipId: json['membershipId']?.toString(),
      );
}*/