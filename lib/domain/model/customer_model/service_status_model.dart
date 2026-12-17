// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'service_status_model.g.dart';

@JsonSerializable(explicitToJson: true)
class ServiceStatusResModel {
  final bool? success;
  final String? message;
  final ServiceStatusData? data;

  ServiceStatusResModel({this.success, this.message, this.data});

  factory ServiceStatusResModel.fromJson(Map<String, dynamic> json) => _$ServiceStatusResModelFromJson(json);
  Map<String, dynamic> toJson() => _$ServiceStatusResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ServiceStatusData {
  final bool? paused;
  final String? reason;
  final String? since;
  final String? title;
  final String? banner;
  final WhatThisMeansModel? whatThisMeans;
  final StatusCompanyModel? company;
  final OutstandingInvoicesModel? outstanding;
  final List<StatusActionModel>? actions;

  ServiceStatusData({
    this.paused,
    this.reason,
    this.since,
    this.title,
    this.banner,
    this.whatThisMeans,
    this.company,
    this.outstanding,
    this.actions,
  });

  factory ServiceStatusData.fromJson(Map<String, dynamic> json) => _$ServiceStatusDataFromJson(json);
  Map<String, dynamic> toJson() => _$ServiceStatusDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class WhatThisMeansModel {
  final String? heading;
  final String? body;
  final bool? historyAvailable;
  final bool? canPayInvoices;
  final bool? canRequestService;

  WhatThisMeansModel({
    this.heading,
    this.body,
    this.historyAvailable,
    this.canPayInvoices,
    this.canRequestService,
  });

  factory WhatThisMeansModel.fromJson(Map<String, dynamic> json) => _$WhatThisMeansModelFromJson(json);
  Map<String, dynamic> toJson() => _$WhatThisMeansModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class StatusCompanyModel {
  final String? id;
  final String? name;
  final String? phone;
  final String? email;
  final String? logoUrl;

  StatusCompanyModel({
    this.id,
    this.name,
    this.phone,
    this.email,
    this.logoUrl,
  });

  factory StatusCompanyModel.fromJson(Map<String, dynamic> json) => _$StatusCompanyModelFromJson(json);
  Map<String, dynamic> toJson() => _$StatusCompanyModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class OutstandingInvoicesModel {
  final int? count;
  final int? totalInCents;
  final String? badge;
  final String? firstInvoiceId;
  final String? payLink;

  OutstandingInvoicesModel({
    this.count,
    this.totalInCents,
    this.badge,
    this.firstInvoiceId,
    this.payLink,
  });

  factory OutstandingInvoicesModel.fromJson(Map<String, dynamic> json) => _$OutstandingInvoicesModelFromJson(json);
  Map<String, dynamic> toJson() => _$OutstandingInvoicesModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class StatusActionModel {
  final String? key;
  final String? label;
  final String? screen;
  final String? id;
  final String? badge;
  final bool? enabled;
  final String? phone;
  final String? email;

  StatusActionModel({
    this.key,
    this.label,
    this.screen,
    this.id,
    this.badge,
    this.enabled,
    this.phone,
    this.email,
  });

  factory StatusActionModel.fromJson(Map<String, dynamic> json) => _$StatusActionModelFromJson(json);
  Map<String, dynamic> toJson() => _$StatusActionModelToJson(this);
}