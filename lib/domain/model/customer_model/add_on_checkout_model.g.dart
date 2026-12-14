// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_on_checkout_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddOnQuoteResModel _$AddOnQuoteResModelFromJson(Map<String, dynamic> json) =>
    AddOnQuoteResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : AddOnQuoteData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AddOnQuoteResModelToJson(AddOnQuoteResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

AddOnQuoteData _$AddOnQuoteDataFromJson(Map<String, dynamic> json) =>
    AddOnQuoteData(
      addOn: json['addOn'] == null
          ? null
          : AddOnItemModel.fromJson(json['addOn'] as Map<String, dynamic>),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      discount: json['discount'],
      discountInCents: (json['discountInCents'] as num?)?.toInt() ?? 0,
      subtotalInCents: (json['subtotalInCents'] as num?)?.toInt() ?? 0,
      taxInCents: (json['taxInCents'] as num?)?.toInt() ?? 0,
      taxRate: json['taxRate'] as num? ?? 0,
      totalInCents: (json['totalInCents'] as num?)?.toInt() ?? 0,
      feeInCents: (json['feeInCents'] as num?)?.toInt() ?? 0,
      feeRateBps: (json['feeRateBps'] as num?)?.toInt() ?? 0,
      chargedInCents: (json['chargedInCents'] as num?)?.toInt() ?? 0,
      note: json['note'] as String?,
    );

Map<String, dynamic> _$AddOnQuoteDataToJson(AddOnQuoteData instance) =>
    <String, dynamic>{
      'addOn': instance.addOn?.toJson(),
      'quantity': instance.quantity,
      'discount': instance.discount,
      'discountInCents': instance.discountInCents,
      'subtotalInCents': instance.subtotalInCents,
      'taxInCents': instance.taxInCents,
      'taxRate': instance.taxRate,
      'totalInCents': instance.totalInCents,
      'feeInCents': instance.feeInCents,
      'feeRateBps': instance.feeRateBps,
      'chargedInCents': instance.chargedInCents,
      'note': instance.note,
    };

AddOnOrderResModel _$AddOnOrderResModelFromJson(Map<String, dynamic> json) =>
    AddOnOrderResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : AddOnOrderData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AddOnOrderResModelToJson(AddOnOrderResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

AddOnOrderData _$AddOnOrderDataFromJson(Map<String, dynamic> json) =>
    AddOnOrderData(
      status: json['status'] as String?,
      workOrderId: json['workOrderId'] as String?,
      workOrderNumber: json['workOrderNumber'] as String?,
      invoiceId: json['invoiceId'] as String?,
      receipt: json['receipt'] == null
          ? null
          : AddOnReceiptModel.fromJson(json['receipt'] as Map<String, dynamic>),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$AddOnOrderDataToJson(AddOnOrderData instance) =>
    <String, dynamic>{
      'status': instance.status,
      'workOrderId': instance.workOrderId,
      'workOrderNumber': instance.workOrderNumber,
      'invoiceId': instance.invoiceId,
      'receipt': instance.receipt?.toJson(),
      'message': instance.message,
    };

AddOnReceiptModel _$AddOnReceiptModelFromJson(Map<String, dynamic> json) =>
    AddOnReceiptModel(
      receiptNumber: json['receiptNumber'] as String?,
      transactionId: json['transactionId'] as String?,
      amountPaidInCents: (json['amountPaidInCents'] as num?)?.toInt() ?? 0,
      feeInCents: (json['feeInCents'] as num?)?.toInt() ?? 0,
      totalChargedInCents: (json['totalChargedInCents'] as num?)?.toInt() ?? 0,
      settledAt: json['settledAt'] as String?,
      invoiceNumber: json['invoiceNumber'] as String?,
      remainingBalanceInCents:
          (json['remainingBalanceInCents'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$AddOnReceiptModelToJson(AddOnReceiptModel instance) =>
    <String, dynamic>{
      'receiptNumber': instance.receiptNumber,
      'transactionId': instance.transactionId,
      'amountPaidInCents': instance.amountPaidInCents,
      'feeInCents': instance.feeInCents,
      'totalChargedInCents': instance.totalChargedInCents,
      'settledAt': instance.settledAt,
      'invoiceNumber': instance.invoiceNumber,
      'remainingBalanceInCents': instance.remainingBalanceInCents,
    };

CancelAddOnOrderResModel _$CancelAddOnOrderResModelFromJson(
        Map<String, dynamic> json) =>
    CancelAddOnOrderResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : CancelAddOnOrderData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CancelAddOnOrderResModelToJson(
        CancelAddOnOrderResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

CancelAddOnOrderData _$CancelAddOnOrderDataFromJson(
        Map<String, dynamic> json) =>
    CancelAddOnOrderData(
      workOrderId: json['workOrderId'] as String?,
      status: json['status'] as String?,
      refundRequested: json['refundRequested'] as bool? ?? false,
    );

Map<String, dynamic> _$CancelAddOnOrderDataToJson(
        CancelAddOnOrderData instance) =>
    <String, dynamic>{
      'workOrderId': instance.workOrderId,
      'status': instance.status,
      'refundRequested': instance.refundRequested,
    };
