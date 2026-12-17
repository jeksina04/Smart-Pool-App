// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_invoices_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerInvoicesResModel _$CustomerInvoicesResModelFromJson(
        Map<String, dynamic> json) =>
    CustomerInvoicesResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : CustomerInvoicesData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CustomerInvoicesResModelToJson(
        CustomerInvoicesResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

CustomerInvoicesData _$CustomerInvoicesDataFromJson(
        Map<String, dynamic> json) =>
    CustomerInvoicesData(
      due: (json['due'] as List<dynamic>?)
          ?.map((e) => InvoiceItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      paid: (json['paid'] as List<dynamic>?)
          ?.map((e) => InvoiceItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalBalanceDueInCents: (json['totalBalanceDueInCents'] as num?)?.toInt(),
      autoPayEnabled: json['autoPayEnabled'] as bool?,
      paymentMethods: (json['paymentMethods'] as List<dynamic>?)
          ?.map((e) =>
              InvoicePaymentMethodModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CustomerInvoicesDataToJson(
        CustomerInvoicesData instance) =>
    <String, dynamic>{
      'due': instance.due?.map((e) => e.toJson()).toList(),
      'paid': instance.paid?.map((e) => e.toJson()).toList(),
      'totalBalanceDueInCents': instance.totalBalanceDueInCents,
      'autoPayEnabled': instance.autoPayEnabled,
      'paymentMethods':
          instance.paymentMethods?.map((e) => e.toJson()).toList(),
    };

InvoiceItemModel _$InvoiceItemModelFromJson(Map<String, dynamic> json) =>
    InvoiceItemModel(
      id: json['id'] as String?,
      invoiceNumber: (json['invoiceNumber'] as num?)?.toInt(),
      invoiceNumberFormatted: json['invoiceNumberFormatted'] as String?,
      status: json['status'] as String?,
      issuedAt: json['issuedAt'] as String?,
      dueAt: json['dueAt'] as String?,
      totalInCents: (json['totalInCents'] as num?)?.toInt(),
      balanceDueInCents: (json['balanceDueInCents'] as num?)?.toInt(),
      payLinkUrl: json['payLinkUrl'] as String?,
      lines: (json['lines'] as List<dynamic>?)
          ?.map((e) => InvoiceLineItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      paidAt: json['paidAt'] as String?,
      paidWith: json['paidWith'] == null
          ? null
          : InvoicePaidWithModel.fromJson(
              json['paidWith'] as Map<String, dynamic>),
      receiptPath: json['receiptPath'] as String?,
    );

Map<String, dynamic> _$InvoiceItemModelToJson(InvoiceItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'invoiceNumber': instance.invoiceNumber,
      'invoiceNumberFormatted': instance.invoiceNumberFormatted,
      'status': instance.status,
      'issuedAt': instance.issuedAt,
      'dueAt': instance.dueAt,
      'totalInCents': instance.totalInCents,
      'balanceDueInCents': instance.balanceDueInCents,
      'payLinkUrl': instance.payLinkUrl,
      'lines': instance.lines?.map((e) => e.toJson()).toList(),
      'paidAt': instance.paidAt,
      'paidWith': instance.paidWith?.toJson(),
      'receiptPath': instance.receiptPath,
    };

InvoiceLineItemModel _$InvoiceLineItemModelFromJson(
        Map<String, dynamic> json) =>
    InvoiceLineItemModel(
      description: json['description'] as String?,
      amountInCents: (json['amountInCents'] as num?)?.toInt(),
    );

Map<String, dynamic> _$InvoiceLineItemModelToJson(
        InvoiceLineItemModel instance) =>
    <String, dynamic>{
      'description': instance.description,
      'amountInCents': instance.amountInCents,
    };

InvoicePaidWithModel _$InvoicePaidWithModelFromJson(
        Map<String, dynamic> json) =>
    InvoicePaidWithModel(
      method: json['method'] as String?,
      label: json['label'] as String?,
    );

Map<String, dynamic> _$InvoicePaidWithModelToJson(
        InvoicePaidWithModel instance) =>
    <String, dynamic>{
      'method': instance.method,
      'label': instance.label,
    };

InvoicePaymentMethodModel _$InvoicePaymentMethodModelFromJson(
        Map<String, dynamic> json) =>
    InvoicePaymentMethodModel(
      id: json['id'] as String?,
      type: json['type'] as String?,
      brand: json['brand'] as String?,
      last4: json['last4'] as String?,
      expMonth: (json['expMonth'] as num?)?.toInt(),
      expYear: (json['expYear'] as num?)?.toInt(),
      isDefault: json['isDefault'] as bool?,
      autoPayEnabled: json['autoPayEnabled'] as bool?,
    );

Map<String, dynamic> _$InvoicePaymentMethodModelToJson(
        InvoicePaymentMethodModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'brand': instance.brand,
      'last4': instance.last4,
      'expMonth': instance.expMonth,
      'expYear': instance.expYear,
      'isDefault': instance.isDefault,
      'autoPayEnabled': instance.autoPayEnabled,
    };
