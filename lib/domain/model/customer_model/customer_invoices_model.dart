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
  final List<InvoicePaymentMethodModel>? paymentMethods;

  CustomerInvoicesData({
    this.due,
    this.paid,
    this.totalBalanceDueInCents,
    this.autoPayEnabled,
    this.paymentMethods,
  });

  factory CustomerInvoicesData.fromJson(Map<String, dynamic> json) => _$CustomerInvoicesDataFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerInvoicesDataToJson(this);

  int get dueCount => due?.length ?? 0;

  String get formattedTotalBalanceDue {
    final cents = totalBalanceDueInCents ?? 0;
    final dollars = cents / 100.0;
    return '\$${dollars.toStringAsFixed(2)}';
  }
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
  final String? payLinkUrl;
  final List<InvoiceLineItemModel>? lines;
  final String? paidAt;
  final InvoicePaidWithModel? paidWith;
  final String? receiptPath;

  InvoiceItemModel({
    this.id,
    this.invoiceNumber,
    this.invoiceNumberFormatted,
    this.status,
    this.issuedAt,
    this.dueAt,
    this.totalInCents,
    this.balanceDueInCents,
    this.payLinkUrl,
    this.lines,
    this.paidAt,
    this.paidWith,
    this.receiptPath,
  });

  factory InvoiceItemModel.fromJson(Map<String, dynamic> json) => _$InvoiceItemModelFromJson(json);
  Map<String, dynamic> toJson() => _$InvoiceItemModelToJson(this);

  String get formattedAmount {
    final cents = (status == 'paid' ? totalInCents : balanceDueInCents) ?? totalInCents ?? 0;
    final dollars = cents / 100.0;
    return '\$${dollars.toStringAsFixed(2)}';
  }

  String get lineSummary {
    if (lines != null && lines!.isNotEmpty) {
      return lines!.map((l) => l.description).where((d) => d != null).join(' · ');
    }
    return 'Pool service';
  }

  String get monthName {
    if (issuedAt == null) return '';
    try {
      final date = DateTime.parse(issuedAt!);
      const months = [
        'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'
      ];
      return months[date.month - 1];
    } catch (_) {
      return '';
    }
  }

  String get formattedPaidDate {
    if (paidAt == null) return '';
    try {
      final date = DateTime.parse(paidAt!);
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${date.day} ${months[date.month - 1]}';
    } catch (_) {
      return '';
    }
  }

  bool get isOverdue {
    if (dueAt == null || status == 'paid') return false;
    try {
      final dueDate = DateTime.parse(dueAt!);
      return DateTime.now().isAfter(dueDate);
    } catch (_) {
      return false;
    }
  }

  Map<String, dynamic> toUiMap() {
    return {
      'id': invoiceNumberFormatted ?? id ?? '',
      'invoiceId': id ?? '',
      'month': monthName,
      'desc': lineSummary,
      'amount': formattedAmount,
      'isDue': status != 'paid',
      'dueDate': dueAt ?? '',
      'paidDate': formattedPaidDate,
      'paymentMethod': paidWith?.label ?? 'Card',
      'summary': lineSummary,
      'receiptPath': receiptPath ?? '',
      'payLinkUrl': payLinkUrl ?? '',
      'isOverdue': isOverdue,
    };
  }
}

@JsonSerializable()
class InvoiceLineItemModel {
  final String? description;
  final int? amountInCents;

  InvoiceLineItemModel({this.description, this.amountInCents});

  factory InvoiceLineItemModel.fromJson(Map<String, dynamic> json) => _$InvoiceLineItemModelFromJson(json);
  Map<String, dynamic> toJson() => _$InvoiceLineItemModelToJson(this);
}

@JsonSerializable()
class InvoicePaidWithModel {
  final String? method;
  final String? label;

  InvoicePaidWithModel({this.method, this.label});

  factory InvoicePaidWithModel.fromJson(Map<String, dynamic> json) => _$InvoicePaidWithModelFromJson(json);
  Map<String, dynamic> toJson() => _$InvoicePaidWithModelToJson(this);
}

@JsonSerializable()
class InvoicePaymentMethodModel {
  final String? id;
  final String? type;
  final String? brand;
  final String? last4;
  final int? expMonth;
  final int? expYear;
  final bool? isDefault;
  final bool? autoPayEnabled;

  InvoicePaymentMethodModel({
    this.id,
    this.type,
    this.brand,
    this.last4,
    this.expMonth,
    this.expYear,
    this.isDefault,
    this.autoPayEnabled,
  });

  factory InvoicePaymentMethodModel.fromJson(Map<String, dynamic> json) => _$InvoicePaymentMethodModelFromJson(json);
  Map<String, dynamic> toJson() => _$InvoicePaymentMethodModelToJson(this);
}