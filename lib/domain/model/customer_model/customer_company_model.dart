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

/*class CustomerCompanyResModel {
  final bool? success;
  final String? message;
  final CustomerCompanyData? data;

  CustomerCompanyResModel({this.success, this.message, this.data});

  factory CustomerCompanyResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return CustomerCompanyResModel();
    return CustomerCompanyResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] is Map<String, dynamic>
          ? CustomerCompanyData.fromJson(json['data'])
          : null,
    );
  }
}

class CustomerCompanyData {
  final CompanyDetailModel? activeCompany;
  final List<CompanyDetailModel>? linkedCompanies;
  final List<CompanyDetailModel>? endedCompanies;

  CustomerCompanyData({this.activeCompany, this.linkedCompanies, this.endedCompanies});

  factory CustomerCompanyData.fromJson(Map<String, dynamic> json) => CustomerCompanyData(
    activeCompany: json['activeCompany'] is Map<String, dynamic>
        ? CompanyDetailModel.fromJson(json['activeCompany'])
        : null,
    linkedCompanies: json['linkedCompanies'] is List
        ? (json['linkedCompanies'] as List)
        .map((i) => CompanyDetailModel.fromJson(i))
        .toList()
        : [],
    endedCompanies: json['endedCompanies'] is List
        ? (json['endedCompanies'] as List)
        .map((i) => CompanyDetailModel.fromJson(i))
        .toList()
        : [],
  );

  bool get canSwitchCompany => (linkedCompanies?.length ?? 0) > 1;
}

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

  factory CompanyDetailModel.fromJson(Map<String, dynamic> json) => CompanyDetailModel(
    id: json['id']?.toString(),
    membershipId: json['membershipId']?.toString(),
    name: json['name'] as String?,
    phone: json['phone'] as String?,
    email: json['email'] as String?,
    logoUrl: json['logoUrl'] as String?,
    address: json['address'] as String?,
    licenseNumber: json['licenseNumber'] as String?,
    licence: json['licence'] is Map<String, dynamic>
        ? LicenceModel.fromJson(json['licence'])
        : null,
    officeHours: json['officeHours'] as String?,
    customerSince: json['customerSince'] as String?,
    endedAt: json['endedAt'] as String?,
    visitsCount: (json['visitsCount'] as num?)?.toInt(),
    technicians: json['technicians'] is List
        ? (json['technicians'] as List)
        .map((i) => TechnicianModel.fromJson(i))
        .toList()
        : [],
    account: json['account'] is Map<String, dynamic>
        ? AccountDetailModel.fromJson(json['account'])
        : null,
    status: json['status'] as String?,
    isCurrent: json['isCurrent'] as bool?,
    serviceAddress: json['serviceAddress'] as String?,
    frequency: json['frequency'] as String?,
    invoicesDue: (json['invoicesDue'] as num?)?.toInt(),
    balanceDueInCents: (json['balanceDueInCents'] as num?)?.toInt(),
  );

  String get companyInitials {
    if (name == null || name!.isEmpty) return 'CP';
    final parts = name!.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].length >= 2) {
      return parts[0].substring(0, 2).toUpperCase();
    }
    return 'CP';
  }
}

class LicenceModel {
  final String? number;
  final String? type;
  final String? summary;

  LicenceModel({this.number, this.type, this.summary});

  factory LicenceModel.fromJson(Map<String, dynamic> json) => LicenceModel(
    number: json['number'] as String?,
    type: json['type'] as String?,
    summary: json['summary'] as String?,
  );
}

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

  factory TechnicianModel.fromJson(Map<String, dynamic> json) => TechnicianModel(
    membershipId: json['membershipId']?.toString(),
    name: json['name'] as String?,
    role: json['role'] as String?,
    visits: (json['visits'] as num?)?.toInt(),
    note: json['note'] as String?,
    lastVisitAt: json['lastVisitAt'] as String?,
    active: json['active'] as bool?,
  );

  String get subtitleText {
    final parts = <String>[];
    if (role != null && role!.isNotEmpty) parts.add(role!);
    if (note != null && note!.isNotEmpty) parts.add(note!);
    return parts.join(' · ');
  }
}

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

  factory AccountDetailModel.fromJson(Map<String, dynamic> json) => AccountDetailModel(
    planName: json['planName'] as String?,
    serviceDay: json['serviceDay'] as String?,
    customerReference: json['customerReference'] as String?,
    serviceAgreement: json['serviceAgreement'] is Map<String, dynamic>
        ? ServiceAgreementModel.fromJson(json['serviceAgreement'])
        : null,
  );
}

class ServiceAgreementModel {
  final String? documentId;
  final String? title;

  ServiceAgreementModel({this.documentId, this.title});

  factory ServiceAgreementModel.fromJson(Map<String, dynamic> json) => ServiceAgreementModel(
    documentId: json['documentId']?.toString(),
    title: json['title'] as String?,
  );
}*/