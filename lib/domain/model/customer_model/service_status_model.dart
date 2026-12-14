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

/*class ServiceStatusResModel {
  final bool? success;
  final String? message;
  final ServiceStatusData? data;

  ServiceStatusResModel({this.success, this.message, this.data});

  factory ServiceStatusResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return ServiceStatusResModel();
    return ServiceStatusResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] is Map<String, dynamic>
          ? ServiceStatusData.fromJson(json['data'])
          : null,
    );
  }
}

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

  factory ServiceStatusData.fromJson(Map<String, dynamic> json) => ServiceStatusData(
    paused: json['paused'] as bool?,
    reason: json['reason'] as String?,
    since: json['since'] as String?,
    title: json['title'] as String?,
    banner: json['banner'] as String?,
    whatThisMeans: json['whatThisMeans'] is Map<String, dynamic>
        ? WhatThisMeansModel.fromJson(json['whatThisMeans'])
        : null,
    company: json['company'] is Map<String, dynamic>
        ? StatusCompanyModel.fromJson(json['company'])
        : null,
    outstanding: json['outstanding'] is Map<String, dynamic>
        ? OutstandingInvoicesModel.fromJson(json['outstanding'])
        : null,
    actions: json['actions'] is List
        ? (json['actions'] as List)
        .map((i) => StatusActionModel.fromJson(i))
        .toList()
        : [],
  );
}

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

  factory WhatThisMeansModel.fromJson(Map<String, dynamic> json) => WhatThisMeansModel(
    heading: json['heading'] as String?,
    body: json['body'] as String?,
    historyAvailable: json['historyAvailable'] as bool?,
    canPayInvoices: json['canPayInvoices'] as bool?,
    canRequestService: json['canRequestService'] as bool?,
  );
}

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

  factory StatusCompanyModel.fromJson(Map<String, dynamic> json) => StatusCompanyModel(
    id: json['id']?.toString(),
    name: json['name'] as String?,
    phone: json['phone'] as String?,
    email: json['email'] as String?,
    logoUrl: json['logoUrl'] as String?,
  );
}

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

  factory OutstandingInvoicesModel.fromJson(Map<String, dynamic> json) =>
      OutstandingInvoicesModel(
        count: (json['count'] as num?)?.toInt(),
        totalInCents: (json['totalInCents'] as num?)?.toInt(),
        badge: json['badge'] as String?,
        firstInvoiceId: json['firstInvoiceId']?.toString(),
        payLink: json['payLink'] as String?,
      );
}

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

  factory StatusActionModel.fromJson(Map<String, dynamic> json) => StatusActionModel(
    key: json['key'] as String?,
    label: json['label'] as String?,
    screen: json['screen'] as String?,
    id: json['id']?.toString(),
    badge: json['badge'] as String?,
    enabled: json['enabled'] as bool?,
    phone: json['phone'] as String?,
    email: json['email'] as String?,
  );
}*/