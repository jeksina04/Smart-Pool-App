// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs


import 'package:json_annotation/json_annotation.dart';

import 'add_ons_model.dart';
part 'add_on_checkout_model.g.dart';

@JsonSerializable(explicitToJson: true)
class AddOnQuoteResModel {
  final bool? success;
  final String? message;
  final AddOnQuoteData? data;

  AddOnQuoteResModel({this.success, this.message, this.data});

  factory AddOnQuoteResModel.fromJson(Map<String, dynamic> json) => _$AddOnQuoteResModelFromJson(json);
  Map<String, dynamic> toJson() => _$AddOnQuoteResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class AddOnQuoteData {
  final AddOnItemModel? addOn;
  final int quantity;
  final dynamic discount;
  final int discountInCents;
  final int subtotalInCents;
  final int taxInCents;
  final num taxRate;
  final int totalInCents;
  final int feeInCents;
  final int feeRateBps;
  final int chargedInCents;
  final String? note;

  AddOnQuoteData({
    this.addOn,
    this.quantity = 1,
    this.discount,
    this.discountInCents = 0,
    this.subtotalInCents = 0,
    this.taxInCents = 0,
    this.taxRate = 0,
    this.totalInCents = 0,
    this.feeInCents = 0,
    this.feeRateBps = 0,
    this.chargedInCents = 0,
    this.note,
  });

  factory AddOnQuoteData.fromJson(Map<String, dynamic> json) => _$AddOnQuoteDataFromJson(json);
  Map<String, dynamic> toJson() => _$AddOnQuoteDataToJson(this);

  double get subtotalAmount => subtotalInCents / 100.0;
  double get taxAmount => taxInCents / 100.0;
  double get totalAmount => totalInCents / 100.0;
  double get feeAmount => feeInCents / 100.0;
  double get chargedAmount => chargedInCents / 100.0;
}

/// Buy Order Response Model (POST /api/mob/customer/add-ons/{id}/order)
@JsonSerializable(explicitToJson: true)
class AddOnOrderResModel {
  final bool? success;
  final String? message;
  final AddOnOrderData? data;

  AddOnOrderResModel({this.success, this.message, this.data});

  factory AddOnOrderResModel.fromJson(Map<String, dynamic> json) => _$AddOnOrderResModelFromJson(json);
  Map<String, dynamic> toJson() => _$AddOnOrderResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class AddOnOrderData {
  final String? status;
  final String? workOrderId;
  final String? workOrderNumber;
  final String? invoiceId;
  final AddOnReceiptModel? receipt;
  final String? message;

  AddOnOrderData({
    this.status,
    this.workOrderId,
    this.workOrderNumber,
    this.invoiceId,
    this.receipt,
    this.message,
  });

  factory AddOnOrderData.fromJson(Map<String, dynamic> json) => _$AddOnOrderDataFromJson(json);
  Map<String, dynamic> toJson() => _$AddOnOrderDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class AddOnReceiptModel {
  final String? receiptNumber;
  final String? transactionId;
  final int amountPaidInCents;
  final int feeInCents;
  final int totalChargedInCents;
  final String? settledAt;
  final String? invoiceNumber;
  final int remainingBalanceInCents;

  AddOnReceiptModel({
    this.receiptNumber,
    this.transactionId,
    this.amountPaidInCents = 0,
    this.feeInCents = 0,
    this.totalChargedInCents = 0,
    this.settledAt,
    this.invoiceNumber,
    this.remainingBalanceInCents = 0,
  });

  factory AddOnReceiptModel.fromJson(Map<String, dynamic> json) => _$AddOnReceiptModelFromJson(json);
  Map<String, dynamic> toJson() => _$AddOnReceiptModelToJson(this);
}

/// Cancel Order Response Model (POST /api/mob/customer/add-on-orders/{id}/cancel)
@JsonSerializable(explicitToJson: true)
class CancelAddOnOrderResModel {
  final bool? success;
  final String? message;
  final CancelAddOnOrderData? data;

  CancelAddOnOrderResModel({this.success, this.message, this.data});

  factory CancelAddOnOrderResModel.fromJson(Map<String, dynamic> json) => _$CancelAddOnOrderResModelFromJson(json);
  Map<String, dynamic> toJson() => _$CancelAddOnOrderResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CancelAddOnOrderData {
  final String? workOrderId;
  final String? status;
  final bool refundRequested;

  CancelAddOnOrderData({this.workOrderId, this.status, this.refundRequested = false});

  factory CancelAddOnOrderData.fromJson(Map<String, dynamic> json) => _$CancelAddOnOrderDataFromJson(json);
  Map<String, dynamic> toJson() => _$CancelAddOnOrderDataToJson(this);
}
