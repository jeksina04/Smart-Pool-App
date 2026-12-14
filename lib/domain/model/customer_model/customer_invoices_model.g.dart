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
    );

Map<String, dynamic> _$CustomerInvoicesDataToJson(
        CustomerInvoicesData instance) =>
    <String, dynamic>{
      'due': instance.due?.map((e) => e.toJson()).toList(),
      'paid': instance.paid?.map((e) => e.toJson()).toList(),
      'totalBalanceDueInCents': instance.totalBalanceDueInCents,
      'autoPayEnabled': instance.autoPayEnabled,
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
    };
