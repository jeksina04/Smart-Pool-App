// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_status_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ServiceStatusResModel _$ServiceStatusResModelFromJson(
        Map<String, dynamic> json) =>
    ServiceStatusResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : ServiceStatusData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ServiceStatusResModelToJson(
        ServiceStatusResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

ServiceStatusData _$ServiceStatusDataFromJson(Map<String, dynamic> json) =>
    ServiceStatusData(
      paused: json['paused'] as bool?,
      reason: json['reason'] as String?,
      since: json['since'] as String?,
      title: json['title'] as String?,
      banner: json['banner'] as String?,
      whatThisMeans: json['whatThisMeans'] == null
          ? null
          : WhatThisMeansModel.fromJson(
              json['whatThisMeans'] as Map<String, dynamic>),
      company: json['company'] == null
          ? null
          : StatusCompanyModel.fromJson(
              json['company'] as Map<String, dynamic>),
      outstanding: json['outstanding'] == null
          ? null
          : OutstandingInvoicesModel.fromJson(
              json['outstanding'] as Map<String, dynamic>),
      actions: (json['actions'] as List<dynamic>?)
          ?.map((e) => StatusActionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ServiceStatusDataToJson(ServiceStatusData instance) =>
    <String, dynamic>{
      'paused': instance.paused,
      'reason': instance.reason,
      'since': instance.since,
      'title': instance.title,
      'banner': instance.banner,
      'whatThisMeans': instance.whatThisMeans?.toJson(),
      'company': instance.company?.toJson(),
      'outstanding': instance.outstanding?.toJson(),
      'actions': instance.actions?.map((e) => e.toJson()).toList(),
    };

WhatThisMeansModel _$WhatThisMeansModelFromJson(Map<String, dynamic> json) =>
    WhatThisMeansModel(
      heading: json['heading'] as String?,
      body: json['body'] as String?,
      historyAvailable: json['historyAvailable'] as bool?,
      canPayInvoices: json['canPayInvoices'] as bool?,
      canRequestService: json['canRequestService'] as bool?,
    );

Map<String, dynamic> _$WhatThisMeansModelToJson(WhatThisMeansModel instance) =>
    <String, dynamic>{
      'heading': instance.heading,
      'body': instance.body,
      'historyAvailable': instance.historyAvailable,
      'canPayInvoices': instance.canPayInvoices,
      'canRequestService': instance.canRequestService,
    };

StatusCompanyModel _$StatusCompanyModelFromJson(Map<String, dynamic> json) =>
    StatusCompanyModel(
      id: json['id'] as String?,
      name: json['name'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      logoUrl: json['logoUrl'] as String?,
    );

Map<String, dynamic> _$StatusCompanyModelToJson(StatusCompanyModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'phone': instance.phone,
      'email': instance.email,
      'logoUrl': instance.logoUrl,
    };

OutstandingInvoicesModel _$OutstandingInvoicesModelFromJson(
        Map<String, dynamic> json) =>
    OutstandingInvoicesModel(
      count: (json['count'] as num?)?.toInt(),
      totalInCents: (json['totalInCents'] as num?)?.toInt(),
      badge: json['badge'] as String?,
      firstInvoiceId: json['firstInvoiceId'] as String?,
      payLink: json['payLink'] as String?,
    );

Map<String, dynamic> _$OutstandingInvoicesModelToJson(
        OutstandingInvoicesModel instance) =>
    <String, dynamic>{
      'count': instance.count,
      'totalInCents': instance.totalInCents,
      'badge': instance.badge,
      'firstInvoiceId': instance.firstInvoiceId,
      'payLink': instance.payLink,
    };

StatusActionModel _$StatusActionModelFromJson(Map<String, dynamic> json) =>
    StatusActionModel(
      key: json['key'] as String?,
      label: json['label'] as String?,
      screen: json['screen'] as String?,
      id: json['id'] as String?,
      badge: json['badge'] as String?,
      enabled: json['enabled'] as bool?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
    );

Map<String, dynamic> _$StatusActionModelToJson(StatusActionModel instance) =>
    <String, dynamic>{
      'key': instance.key,
      'label': instance.label,
      'screen': instance.screen,
      'id': instance.id,
      'badge': instance.badge,
      'enabled': instance.enabled,
      'phone': instance.phone,
      'email': instance.email,
    };
