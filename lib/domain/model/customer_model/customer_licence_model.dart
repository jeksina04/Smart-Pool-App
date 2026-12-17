// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'customer_licence_model.g.dart';

@JsonSerializable(explicitToJson: true)
class CustomerLicenceResModel {
  final bool? success;
  final String? message;
  final CustomerLicenceData? data;

  CustomerLicenceResModel({this.success, this.message, this.data});

  factory CustomerLicenceResModel.fromJson(Map<String, dynamic> json) => _$CustomerLicenceResModelFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerLicenceResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CustomerLicenceData {
  final String? companyName;
  final LicenceDetailModel? licence;
  final List<InsuranceDetailModel>? insurance;
  final String? certificateUrl;
  final String? disclaimer;

  CustomerLicenceData({
    this.companyName,
    this.licence,
    this.insurance,
    this.certificateUrl,
    this.disclaimer,
  });

  factory CustomerLicenceData.fromJson(Map<String, dynamic> json) => _$CustomerLicenceDataFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerLicenceDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class LicenceDetailModel {
  final String? number;
  final String? type;
  final String? issuedBy;
  final String? expiresAt;
  final bool? expired;
  final String? status;
  final String? verifyUrl;

  LicenceDetailModel({
    this.number,
    this.type,
    this.issuedBy,
    this.expiresAt,
    this.expired,
    this.status,
    this.verifyUrl,
  });

  factory LicenceDetailModel.fromJson(Map<String, dynamic> json) => _$LicenceDetailModelFromJson(json);
  Map<String, dynamic> toJson() => _$LicenceDetailModelToJson(this);

  String get formattedExpiresDate {
    if (expiresAt == null || expiresAt!.isEmpty) return '';
    try {
      final dt = DateTime.parse(expiresAt!);
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return expiresAt!;
    }
  }
}

@JsonSerializable(explicitToJson: true)
class InsuranceDetailModel {
  final String? kind;
  final String? insurer;
  final String? coverage;
  final String? expiresAt;
  final bool? expired;

  InsuranceDetailModel({
    this.kind,
    this.insurer,
    this.coverage,
    this.expiresAt,
    this.expired,
  });

  factory InsuranceDetailModel.fromJson(Map<String, dynamic> json) => _$InsuranceDetailModelFromJson(json);
  Map<String, dynamic> toJson() => _$InsuranceDetailModelToJson(this);

  String get formattedExpiresDate {
    if (expiresAt == null || expiresAt!.isEmpty) return '';
    try {
      final dt = DateTime.parse(expiresAt!);
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return expiresAt!;
    }
  }

  String get subtitleText {
    final parts = <String>[];
    if (insurer != null && insurer!.isNotEmpty) parts.add(insurer!);
    if (coverage != null && coverage!.isNotEmpty) parts.add(coverage!);
    if (expiresAt != null && expiresAt!.isNotEmpty) {
      parts.add('expires $formattedExpiresDate');
    }
    return parts.join(' · ');
  }
}