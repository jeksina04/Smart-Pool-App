// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_company_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerCompanyResModel _$CustomerCompanyResModelFromJson(
        Map<String, dynamic> json) =>
    CustomerCompanyResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : CustomerCompanyData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CustomerCompanyResModelToJson(
        CustomerCompanyResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

CustomerCompanyData _$CustomerCompanyDataFromJson(Map<String, dynamic> json) =>
    CustomerCompanyData(
      activeCompany: json['activeCompany'] == null
          ? null
          : CompanyDetailModel.fromJson(
              json['activeCompany'] as Map<String, dynamic>),
      linkedCompanies: (json['linkedCompanies'] as List<dynamic>?)
          ?.map((e) => CompanyDetailModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      endedCompanies: (json['endedCompanies'] as List<dynamic>?)
          ?.map((e) => CompanyDetailModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CustomerCompanyDataToJson(
        CustomerCompanyData instance) =>
    <String, dynamic>{
      'activeCompany': instance.activeCompany?.toJson(),
      'linkedCompanies':
          instance.linkedCompanies?.map((e) => e.toJson()).toList(),
      'endedCompanies':
          instance.endedCompanies?.map((e) => e.toJson()).toList(),
    };

CompanyDetailModel _$CompanyDetailModelFromJson(Map<String, dynamic> json) =>
    CompanyDetailModel(
      id: json['id'] as String?,
      membershipId: json['membershipId'] as String?,
      name: json['name'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      logoUrl: json['logoUrl'] as String?,
      address: json['address'] as String?,
      licenseNumber: json['licenseNumber'] as String?,
      licence: json['licence'] == null
          ? null
          : LicenceModel.fromJson(json['licence'] as Map<String, dynamic>),
      officeHours: json['officeHours'] as String?,
      customerSince: json['customerSince'] as String?,
      endedAt: json['endedAt'] as String?,
      visitsCount: (json['visitsCount'] as num?)?.toInt(),
      technicians: (json['technicians'] as List<dynamic>?)
          ?.map((e) => TechnicianModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      account: json['account'] == null
          ? null
          : AccountDetailModel.fromJson(
              json['account'] as Map<String, dynamic>),
      status: json['status'] as String?,
      isCurrent: json['isCurrent'] as bool?,
      serviceAddress: json['serviceAddress'] as String?,
      frequency: json['frequency'] as String?,
      invoicesDue: (json['invoicesDue'] as num?)?.toInt(),
      balanceDueInCents: (json['balanceDueInCents'] as num?)?.toInt(),
    );

Map<String, dynamic> _$CompanyDetailModelToJson(CompanyDetailModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'membershipId': instance.membershipId,
      'name': instance.name,
      'phone': instance.phone,
      'email': instance.email,
      'logoUrl': instance.logoUrl,
      'address': instance.address,
      'licenseNumber': instance.licenseNumber,
      'licence': instance.licence?.toJson(),
      'officeHours': instance.officeHours,
      'customerSince': instance.customerSince,
      'endedAt': instance.endedAt,
      'visitsCount': instance.visitsCount,
      'technicians': instance.technicians?.map((e) => e.toJson()).toList(),
      'account': instance.account?.toJson(),
      'status': instance.status,
      'isCurrent': instance.isCurrent,
      'serviceAddress': instance.serviceAddress,
      'frequency': instance.frequency,
      'invoicesDue': instance.invoicesDue,
      'balanceDueInCents': instance.balanceDueInCents,
    };

LicenceModel _$LicenceModelFromJson(Map<String, dynamic> json) => LicenceModel(
      number: json['number'] as String?,
      type: json['type'] as String?,
      summary: json['summary'] as String?,
    );

Map<String, dynamic> _$LicenceModelToJson(LicenceModel instance) =>
    <String, dynamic>{
      'number': instance.number,
      'type': instance.type,
      'summary': instance.summary,
    };

TechnicianModel _$TechnicianModelFromJson(Map<String, dynamic> json) =>
    TechnicianModel(
      membershipId: json['membershipId'] as String?,
      name: json['name'] as String?,
      role: json['role'] as String?,
      visits: (json['visits'] as num?)?.toInt(),
      note: json['note'] as String?,
      lastVisitAt: json['lastVisitAt'] as String?,
      active: json['active'] as bool?,
    );

Map<String, dynamic> _$TechnicianModelToJson(TechnicianModel instance) =>
    <String, dynamic>{
      'membershipId': instance.membershipId,
      'name': instance.name,
      'role': instance.role,
      'visits': instance.visits,
      'note': instance.note,
      'lastVisitAt': instance.lastVisitAt,
      'active': instance.active,
    };

AccountDetailModel _$AccountDetailModelFromJson(Map<String, dynamic> json) =>
    AccountDetailModel(
      planName: json['planName'] as String?,
      serviceDay: json['serviceDay'] as String?,
      customerReference: json['customerReference'] as String?,
      serviceAgreement: json['serviceAgreement'] == null
          ? null
          : ServiceAgreementModel.fromJson(
              json['serviceAgreement'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AccountDetailModelToJson(AccountDetailModel instance) =>
    <String, dynamic>{
      'planName': instance.planName,
      'serviceDay': instance.serviceDay,
      'customerReference': instance.customerReference,
      'serviceAgreement': instance.serviceAgreement?.toJson(),
    };

ServiceAgreementModel _$ServiceAgreementModelFromJson(
        Map<String, dynamic> json) =>
    ServiceAgreementModel(
      documentId: json['documentId'] as String?,
      title: json['title'] as String?,
    );

Map<String, dynamic> _$ServiceAgreementModelToJson(
        ServiceAgreementModel instance) =>
    <String, dynamic>{
      'documentId': instance.documentId,
      'title': instance.title,
    };
