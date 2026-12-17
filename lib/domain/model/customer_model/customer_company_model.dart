// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'customer_company_model.g.dart';

@JsonSerializable(explicitToJson: true)
class CustomerCompanyResModel {
  final bool? success;
  final String? message;
  final CustomerCompanyData? data;

  CustomerCompanyResModel({this.success, this.message, this.data});

  factory CustomerCompanyResModel.fromJson(Map<String, dynamic> json) => _$CustomerCompanyResModelFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerCompanyResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CustomerCompanyData {
  final CompanyDetailModel? activeCompany;
  final List<CompanyDetailModel>? linkedCompanies;
  final List<CompanyDetailModel>? endedCompanies;

  CustomerCompanyData({this.activeCompany, this.linkedCompanies, this.endedCompanies});

  factory CustomerCompanyData.fromJson(Map<String, dynamic> json) => _$CustomerCompanyDataFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerCompanyDataToJson(this);

  bool get canSwitchCompany => (linkedCompanies?.length ?? 0) > 1;
}

@JsonSerializable(explicitToJson: true)
class CompanyDetailModel {
  final String? id;
  final String? membershipId;
  final String? name;
  final String? phone;
  final String? email;
  final String? logoUrl;
  final String? address;
  final String? licenseNumber;
  final LicenceModel? licence;
  final String? officeHours;
  final String? customerSince;
  final String? endedAt;
  final int? visitsCount;
  final List<TechnicianModel>? technicians;
  final AccountDetailModel? account;
  final String? status;
  final bool? isCurrent;
  final String? serviceAddress;
  final String? frequency;
  final int? invoicesDue;
  final int? balanceDueInCents;

  CompanyDetailModel({
    this.id,
    this.membershipId,
    this.name,
    this.phone,
    this.email,
    this.logoUrl,
    this.address,
    this.licenseNumber,
    this.licence,
    this.officeHours,
    this.customerSince,
    this.endedAt,
    this.visitsCount,
    this.technicians,
    this.account,
    this.status,
    this.isCurrent,
    this.serviceAddress,
    this.frequency,
    this.invoicesDue,
    this.balanceDueInCents,
  });

  factory CompanyDetailModel.fromJson(Map<String, dynamic> json) => _$CompanyDetailModelFromJson(json);
  Map<String, dynamic> toJson() => _$CompanyDetailModelToJson(this);

  String get companyInitials {
    if (name == null || name!.isEmpty) return 'CP';
    final parts = name!.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].length >= 2) {
      return parts[0].substring(0, 2).toUpperCase();
    }
    return '';
  }
}

@JsonSerializable(explicitToJson: true)
class LicenceModel {
  final String? number;
  final String? type;
  final String? summary;

  LicenceModel({this.number, this.type, this.summary});

  factory LicenceModel.fromJson(Map<String, dynamic> json) => _$LicenceModelFromJson(json);
  Map<String, dynamic> toJson() => _$LicenceModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class TechnicianModel {
  final String? membershipId;
  final String? name;
  final String? role;
  final int? visits;
  final String? note;
  final String? lastVisitAt;
  final bool? active;

  TechnicianModel({
    this.membershipId,
    this.name,
    this.role,
    this.visits,
    this.note,
    this.lastVisitAt,
    this.active,
  });

  factory TechnicianModel.fromJson(Map<String, dynamic> json) => _$TechnicianModelFromJson(json);
  Map<String, dynamic> toJson() => _$TechnicianModelToJson(this);

  String get subtitleText {
    final parts = <String>[];
    if (role != null && role!.isNotEmpty) parts.add(role!);
    if (note != null && note!.isNotEmpty) parts.add(note!);
    return parts.join(' · ');
  }
}

@JsonSerializable(explicitToJson: true)
class AccountDetailModel {
  final String? planName;
  final String? serviceDay;
  final String? customerReference;
  final ServiceAgreementModel? serviceAgreement;

  AccountDetailModel({
    this.planName,
    this.serviceDay,
    this.customerReference,
    this.serviceAgreement,
  });

  factory AccountDetailModel.fromJson(Map<String, dynamic> json) => _$AccountDetailModelFromJson(json);
  Map<String, dynamic> toJson() => _$AccountDetailModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ServiceAgreementModel {
  final String? documentId;
  final String? title;

  ServiceAgreementModel({this.documentId, this.title});

  factory ServiceAgreementModel.fromJson(Map<String, dynamic> json) => _$ServiceAgreementModelFromJson(json);
  Map<String, dynamic> toJson() => _$ServiceAgreementModelToJson(this);
}