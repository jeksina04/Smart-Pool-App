// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'pay_invoice_model.g.dart';

// Single Invoice Fee Quote Response
@JsonSerializable(explicitToJson: true)
class InvoiceFeeQuoteResModel {
  final bool? success;
  final String? message;
  final InvoiceFeeQuoteData? data;

  InvoiceFeeQuoteResModel({this.success, this.message, this.data});

  factory InvoiceFeeQuoteResModel.fromJson(Map<String, dynamic> json) =>
      _$InvoiceFeeQuoteResModelFromJson(json);

  Map<String, dynamic> toJson() => _$InvoiceFeeQuoteResModelToJson(this);
}

@JsonSerializable()
class InvoiceFeeQuoteData {
  final int? amountInCents;
  final int? feeInCents;
  final num? feeRateBps;
  final int? totalInCents;
  final String? cardFunding;
  final String? reason;

  InvoiceFeeQuoteData({
    this.amountInCents,
    this.feeInCents,
    this.feeRateBps,
    this.totalInCents,
    this.cardFunding,
    this.reason,
  });

  factory InvoiceFeeQuoteData.fromJson(Map<String, dynamic> json) =>
      _$InvoiceFeeQuoteDataFromJson(json);

  Map<String, dynamic> toJson() => _$InvoiceFeeQuoteDataToJson(this);

  String get formattedAmount => '\$${((amountInCents ?? 0) / 100.0).toStringAsFixed(2)}';
  String get formattedFee => (feeInCents ?? 0) == 0 ? 'No fee' : '\$${((feeInCents ?? 0) / 100.0).toStringAsFixed(2)}';
  String get formattedTotal => '\$${((totalInCents ?? 0) / 100.0).toStringAsFixed(2)}';
}

// Single Invoice Payment Response
@JsonSerializable(explicitToJson: true)
class PayInvoiceResModel {
  final bool? success;
  final String? message;
  final PayInvoiceData? data;

  PayInvoiceResModel({this.success, this.message, this.data});

  factory PayInvoiceResModel.fromJson(Map<String, dynamic> json) =>
      _$PayInvoiceResModelFromJson(json);

  Map<String, dynamic> toJson() => _$PayInvoiceResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class PayInvoiceData {
  final String? message;
  final InvoiceReceiptModel? receipt;
  final dynamic savedPaymentMethod;

  PayInvoiceData({this.message, this.receipt, this.savedPaymentMethod});

  factory PayInvoiceData.fromJson(Map<String, dynamic> json) =>
      _$PayInvoiceDataFromJson(json);

  Map<String, dynamic> toJson() => _$PayInvoiceDataToJson(this);
}

@JsonSerializable()
class InvoiceReceiptModel {
  final String? receiptNumber;
  final String? transactionId;
  final int? amountPaidInCents;
  final int? feeInCents;
  final int? totalChargedInCents;
  final String? settledAt;
  final String? invoiceNumber;
  final int? remainingBalanceInCents;

  InvoiceReceiptModel({
    this.receiptNumber,
    this.transactionId,
    this.amountPaidInCents,
    this.feeInCents,
    this.totalChargedInCents,
    this.settledAt,
    this.invoiceNumber,
    this.remainingBalanceInCents,
  });

  factory InvoiceReceiptModel.fromJson(Map<String, dynamic> json) =>
      _$InvoiceReceiptModelFromJson(json);

  Map<String, dynamic> toJson() => _$InvoiceReceiptModelToJson(this);

  String get formattedAmountPaid => '\$${((amountPaidInCents ?? 0) / 100.0).toStringAsFixed(2)}';
  String get formattedTotalCharged => '\$${((totalChargedInCents ?? 0) / 100.0).toStringAsFixed(2)}';
}

// Pay All Quote Response
@JsonSerializable(explicitToJson: true)
class PayAllQuoteResModel {
  final bool? success;
  final String? message;
  final PayAllQuoteData? data;

  PayAllQuoteResModel({this.success, this.message, this.data});

  factory PayAllQuoteResModel.fromJson(Map<String, dynamic> json) =>
      _$PayAllQuoteResModelFromJson(json);

  Map<String, dynamic> toJson() => _$PayAllQuoteResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class PayAllQuoteData {
  final List<PayAllQuoteInvoiceItem>? invoices;
  final int? amountInCents;
  final int? feeInCents;
  final int? totalInCents;

  PayAllQuoteData({
    this.invoices,
    this.amountInCents,
    this.feeInCents,
    this.totalInCents,
  });

  factory PayAllQuoteData.fromJson(Map<String, dynamic> json) =>
      _$PayAllQuoteDataFromJson(json);

  Map<String, dynamic> toJson() => _$PayAllQuoteDataToJson(this);

  String get formattedAmount => '\$${((amountInCents ?? 0) / 100.0).toStringAsFixed(2)}';
  String get formattedFee => (feeInCents ?? 0) == 0 ? 'No fee' : '\$${((feeInCents ?? 0) / 100.0).toStringAsFixed(2)}';
  String get formattedTotal => '\$${((totalInCents ?? 0) / 100.0).toStringAsFixed(2)}';
}

@JsonSerializable()
class PayAllQuoteInvoiceItem {
  final String? id;
  final String? invoiceNumber;
  final int? balanceInCents;
  final int? feeInCents;

  PayAllQuoteInvoiceItem({
    this.id,
    this.invoiceNumber,
    this.balanceInCents,
    this.feeInCents,
  });

  factory PayAllQuoteInvoiceItem.fromJson(Map<String, dynamic> json) =>
      _$PayAllQuoteInvoiceItemFromJson(json);

  Map<String, dynamic> toJson() => _$PayAllQuoteInvoiceItemToJson(this);
}

// Pay All Response
@JsonSerializable(explicitToJson: true)
class PayAllResModel {
  final bool? success;
  final String? message;
  final PayAllData? data;

  PayAllResModel({this.success, this.message, this.data});

  factory PayAllResModel.fromJson(Map<String, dynamic> json) =>
      _$PayAllResModelFromJson(json);

  Map<String, dynamic> toJson() => _$PayAllResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class PayAllData {
  final List<PayAllPaidItem>? paid;
  final List<dynamic>? failed;
  final int? paidInCents;
  final String? message;

  PayAllData({
    this.paid,
    this.failed,
    this.paidInCents,
    this.message,
  });

  factory PayAllData.fromJson(Map<String, dynamic> json) =>
      _$PayAllDataFromJson(json);

  Map<String, dynamic> toJson() => _$PayAllDataToJson(this);
}

@JsonSerializable()
class PayAllPaidItem {
  final String? invoiceId;
  final String? invoiceNumber;
  final int? amountInCents;

  PayAllPaidItem({this.invoiceId, this.invoiceNumber, this.amountInCents});

  factory PayAllPaidItem.fromJson(Map<String, dynamic> json) =>
      _$PayAllPaidItemFromJson(json);

  Map<String, dynamic> toJson() => _$PayAllPaidItemToJson(this);
}