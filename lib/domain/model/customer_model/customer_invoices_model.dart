// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'customer_invoices_model.g.dart';

@JsonSerializable(explicitToJson: true)
class CustomerInvoicesResModel {
  final bool? success;
  final String? message;
  final CustomerInvoicesData? data;

  CustomerInvoicesResModel({this.success, this.message, this.data});

  factory CustomerInvoicesResModel.fromJson(Map<String, dynamic> json) => _$CustomerInvoicesResModelFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerInvoicesResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CustomerInvoicesData {
  final List<InvoiceItemModel>? due;
  final List<InvoiceItemModel>? paid;
  final int? totalBalanceDueInCents;
  final bool? autoPayEnabled;

  CustomerInvoicesData({
    this.due,
    this.paid,
    this.totalBalanceDueInCents,
    this.autoPayEnabled,
  });

  factory CustomerInvoicesData.fromJson(Map<String, dynamic> json) => _$CustomerInvoicesDataFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerInvoicesDataToJson(this);

  int get dueCount => due?.length ?? 0;
}

@JsonSerializable(explicitToJson: true)
class InvoiceItemModel {
  final String? id;
  final int? invoiceNumber;
  final String? invoiceNumberFormatted;
  final String? status;
  final String? issuedAt;
  final String? dueAt;
  final int? totalInCents;
  final int? balanceDueInCents;

  InvoiceItemModel({
    this.id,
    this.invoiceNumber,
    this.invoiceNumberFormatted,
    this.status,
    this.issuedAt,
    this.dueAt,
    this.totalInCents,
    this.balanceDueInCents,
  });

  factory InvoiceItemModel.fromJson(Map<String, dynamic> json) => _$InvoiceItemModelFromJson(json);
  Map<String, dynamic> toJson() => _$InvoiceItemModelToJson(this);
}

/*class CustomerInvoicesResModel {
  final bool? success;
  final String? message;
  final CustomerInvoicesData? data;

  CustomerInvoicesResModel({this.success, this.message, this.data});

  factory CustomerInvoicesResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return CustomerInvoicesResModel();
    return CustomerInvoicesResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] is Map<String, dynamic>
          ? CustomerInvoicesData.fromJson(json['data'])
          : null,
    );
  }
}

class CustomerInvoicesData {
  final List<InvoiceItemModel>? due;
  final List<InvoiceItemModel>? paid;
  final int? totalBalanceDueInCents;
  final bool? autoPayEnabled;

  CustomerInvoicesData({
    this.due,
    this.paid,
    this.totalBalanceDueInCents,
    this.autoPayEnabled,
  });

  factory CustomerInvoicesData.fromJson(Map<String, dynamic> json) {
    return CustomerInvoicesData(
      due: json['due'] is List
          ? (json['due'] as List).map((i) => InvoiceItemModel.fromJson(i)).toList()
          : [],
      paid: json['paid'] is List
          ? (json['paid'] as List).map((i) => InvoiceItemModel.fromJson(i)).toList()
          : [],
      totalBalanceDueInCents: (json['totalBalanceDueInCents'] as num?)?.toInt(),
      autoPayEnabled: json['autoPayEnabled'] as bool?,
    );
  }

  int get dueCount => due?.length ?? 0;
}

class InvoiceItemModel {
  final String? id;
  final int? invoiceNumber;
  final String? invoiceNumberFormatted;
  final String? status;
  final String? issuedAt;
  final String? dueAt;
  final int? totalInCents;
  final int? balanceDueInCents;

  InvoiceItemModel({
    this.id,
    this.invoiceNumber,
    this.invoiceNumberFormatted,
    this.status,
    this.issuedAt,
    this.dueAt,
    this.totalInCents,
    this.balanceDueInCents,
  });

  factory InvoiceItemModel.fromJson(Map<String, dynamic> json) => InvoiceItemModel(
    id: json['id']?.toString(),
    invoiceNumber: (json['invoiceNumber'] as num?)?.toInt(),
    invoiceNumberFormatted: json['invoiceNumberFormatted'] as String?,
    status: json['status'] as String?,
    issuedAt: json['issuedAt'] as String?,
    dueAt: json['dueAt'] as String?,
    totalInCents: (json['totalInCents'] as num?)?.toInt(),
    balanceDueInCents: (json['balanceDueInCents'] as num?)?.toInt(),
  );
}*/