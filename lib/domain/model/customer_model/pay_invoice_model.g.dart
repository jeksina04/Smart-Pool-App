// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pay_invoice_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvoiceFeeQuoteResModel _$InvoiceFeeQuoteResModelFromJson(
        Map<String, dynamic> json) =>
    InvoiceFeeQuoteResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : InvoiceFeeQuoteData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$InvoiceFeeQuoteResModelToJson(
        InvoiceFeeQuoteResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

InvoiceFeeQuoteData _$InvoiceFeeQuoteDataFromJson(Map<String, dynamic> json) =>
    InvoiceFeeQuoteData(
      amountInCents: (json['amountInCents'] as num?)?.toInt(),
      feeInCents: (json['feeInCents'] as num?)?.toInt(),
      feeRateBps: json['feeRateBps'] as num?,
      totalInCents: (json['totalInCents'] as num?)?.toInt(),
      cardFunding: json['cardFunding'] as String?,
      reason: json['reason'] as String?,
    );

Map<String, dynamic> _$InvoiceFeeQuoteDataToJson(
        InvoiceFeeQuoteData instance) =>
    <String, dynamic>{
      'amountInCents': instance.amountInCents,
      'feeInCents': instance.feeInCents,
      'feeRateBps': instance.feeRateBps,
      'totalInCents': instance.totalInCents,
      'cardFunding': instance.cardFunding,
      'reason': instance.reason,
    };

PayInvoiceResModel _$PayInvoiceResModelFromJson(Map<String, dynamic> json) =>
    PayInvoiceResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : PayInvoiceData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PayInvoiceResModelToJson(PayInvoiceResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

PayInvoiceData _$PayInvoiceDataFromJson(Map<String, dynamic> json) =>
    PayInvoiceData(
      message: json['message'] as String?,
      receipt: json['receipt'] == null
          ? null
          : InvoiceReceiptModel.fromJson(
              json['receipt'] as Map<String, dynamic>),
      savedPaymentMethod: json['savedPaymentMethod'],
    );

Map<String, dynamic> _$PayInvoiceDataToJson(PayInvoiceData instance) =>
    <String, dynamic>{
      'message': instance.message,
      'receipt': instance.receipt?.toJson(),
      'savedPaymentMethod': instance.savedPaymentMethod,
    };

InvoiceReceiptModel _$InvoiceReceiptModelFromJson(Map<String, dynamic> json) =>
    InvoiceReceiptModel(
      receiptNumber: json['receiptNumber'] as String?,
      transactionId: json['transactionId'] as String?,
      amountPaidInCents: (json['amountPaidInCents'] as num?)?.toInt(),
      feeInCents: (json['feeInCents'] as num?)?.toInt(),
      totalChargedInCents: (json['totalChargedInCents'] as num?)?.toInt(),
      settledAt: json['settledAt'] as String?,
      invoiceNumber: json['invoiceNumber'] as String?,
      remainingBalanceInCents:
          (json['remainingBalanceInCents'] as num?)?.toInt(),
    );

Map<String, dynamic> _$InvoiceReceiptModelToJson(
        InvoiceReceiptModel instance) =>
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

PayAllQuoteResModel _$PayAllQuoteResModelFromJson(Map<String, dynamic> json) =>
    PayAllQuoteResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : PayAllQuoteData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PayAllQuoteResModelToJson(
        PayAllQuoteResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

PayAllQuoteData _$PayAllQuoteDataFromJson(Map<String, dynamic> json) =>
    PayAllQuoteData(
      invoices: (json['invoices'] as List<dynamic>?)
          ?.map(
              (e) => PayAllQuoteInvoiceItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      amountInCents: (json['amountInCents'] as num?)?.toInt(),
      feeInCents: (json['feeInCents'] as num?)?.toInt(),
      totalInCents: (json['totalInCents'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PayAllQuoteDataToJson(PayAllQuoteData instance) =>
    <String, dynamic>{
      'invoices': instance.invoices?.map((e) => e.toJson()).toList(),
      'amountInCents': instance.amountInCents,
      'feeInCents': instance.feeInCents,
      'totalInCents': instance.totalInCents,
    };

PayAllQuoteInvoiceItem _$PayAllQuoteInvoiceItemFromJson(
        Map<String, dynamic> json) =>
    PayAllQuoteInvoiceItem(
      id: json['id'] as String?,
      invoiceNumber: json['invoiceNumber'] as String?,
      balanceInCents: (json['balanceInCents'] as num?)?.toInt(),
      feeInCents: (json['feeInCents'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PayAllQuoteInvoiceItemToJson(
        PayAllQuoteInvoiceItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'invoiceNumber': instance.invoiceNumber,
      'balanceInCents': instance.balanceInCents,
      'feeInCents': instance.feeInCents,
    };

PayAllResModel _$PayAllResModelFromJson(Map<String, dynamic> json) =>
    PayAllResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : PayAllData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PayAllResModelToJson(PayAllResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

PayAllData _$PayAllDataFromJson(Map<String, dynamic> json) => PayAllData(
      paid: (json['paid'] as List<dynamic>?)
          ?.map((e) => PayAllPaidItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      failed: json['failed'] as List<dynamic>?,
      paidInCents: (json['paidInCents'] as num?)?.toInt(),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$PayAllDataToJson(PayAllData instance) =>
    <String, dynamic>{
      'paid': instance.paid?.map((e) => e.toJson()).toList(),
      'failed': instance.failed,
      'paidInCents': instance.paidInCents,
      'message': instance.message,
    };

PayAllPaidItem _$PayAllPaidItemFromJson(Map<String, dynamic> json) =>
    PayAllPaidItem(
      invoiceId: json['invoiceId'] as String?,
      invoiceNumber: json['invoiceNumber'] as String?,
      amountInCents: (json['amountInCents'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PayAllPaidItemToJson(PayAllPaidItem instance) =>
    <String, dynamic>{
      'invoiceId': instance.invoiceId,
      'invoiceNumber': instance.invoiceNumber,
      'amountInCents': instance.amountInCents,
    };
