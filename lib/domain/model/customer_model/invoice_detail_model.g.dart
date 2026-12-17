// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice_detail_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvoiceDetailResModel _$InvoiceDetailResModelFromJson(
        Map<String, dynamic> json) =>
    InvoiceDetailResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : InvoiceDetailData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$InvoiceDetailResModelToJson(
        InvoiceDetailResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

InvoiceDetailData _$InvoiceDetailDataFromJson(Map<String, dynamic> json) =>
    InvoiceDetailData(
      invoice: json['invoice'] == null
          ? null
          : InvoiceDetailInfo.fromJson(json['invoice'] as Map<String, dynamic>),
      lines: (json['lines'] as List<dynamic>?)
          ?.map(
              (e) => InvoiceLineItemDetail.fromJson(e as Map<String, dynamic>))
          .toList(),
      linkedVisit: json['linkedVisit'] == null
          ? null
          : InvoiceLinkedVisit.fromJson(
              json['linkedVisit'] as Map<String, dynamic>),
      payments: json['payments'] as List<dynamic>?,
      paymentOptions: json['paymentOptions'] == null
          ? null
          : InvoicePaymentOptions.fromJson(
              json['paymentOptions'] as Map<String, dynamic>),
      payLinkUrl: json['payLinkUrl'] as String?,
    );

Map<String, dynamic> _$InvoiceDetailDataToJson(InvoiceDetailData instance) =>
    <String, dynamic>{
      'invoice': instance.invoice?.toJson(),
      'lines': instance.lines?.map((e) => e.toJson()).toList(),
      'linkedVisit': instance.linkedVisit?.toJson(),
      'payments': instance.payments,
      'paymentOptions': instance.paymentOptions?.toJson(),
      'payLinkUrl': instance.payLinkUrl,
    };

InvoiceDetailInfo _$InvoiceDetailInfoFromJson(Map<String, dynamic> json) =>
    InvoiceDetailInfo(
      id: json['id'] as String?,
      invoiceNumber: (json['invoiceNumber'] as num?)?.toInt(),
      invoiceNumberFormatted: json['invoiceNumberFormatted'] as String?,
      status: json['status'] as String?,
      issueDate: json['issueDate'] as String?,
      dueDate: json['dueDate'] as String?,
      subtotalInCents: (json['subtotalInCents'] as num?)?.toInt(),
      taxInCents: (json['taxInCents'] as num?)?.toInt(),
      totalInCents: (json['totalInCents'] as num?)?.toInt(),
      amountPaidInCents: (json['amountPaidInCents'] as num?)?.toInt(),
      balanceDueInCents: (json['balanceDueInCents'] as num?)?.toInt(),
      billedTo: json['billedTo'] as String?,
      letterhead: json['letterhead'] == null
          ? null
          : InvoiceLetterhead.fromJson(
              json['letterhead'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$InvoiceDetailInfoToJson(InvoiceDetailInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'invoiceNumber': instance.invoiceNumber,
      'invoiceNumberFormatted': instance.invoiceNumberFormatted,
      'status': instance.status,
      'issueDate': instance.issueDate,
      'dueDate': instance.dueDate,
      'subtotalInCents': instance.subtotalInCents,
      'taxInCents': instance.taxInCents,
      'totalInCents': instance.totalInCents,
      'amountPaidInCents': instance.amountPaidInCents,
      'balanceDueInCents': instance.balanceDueInCents,
      'billedTo': instance.billedTo,
      'letterhead': instance.letterhead?.toJson(),
    };

InvoiceLetterhead _$InvoiceLetterheadFromJson(Map<String, dynamic> json) =>
    InvoiceLetterhead(
      tradingName: json['tradingName'] as String?,
      legalName: json['legalName'] as String?,
      addressLine1: json['addressLine1'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      zip: json['zip'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      ein: json['ein'] as String?,
      logoUrl: json['logoUrl'] as String?,
      invoiceAccentColor: json['invoiceAccentColor'] as String?,
    );

Map<String, dynamic> _$InvoiceLetterheadToJson(InvoiceLetterhead instance) =>
    <String, dynamic>{
      'tradingName': instance.tradingName,
      'legalName': instance.legalName,
      'addressLine1': instance.addressLine1,
      'city': instance.city,
      'state': instance.state,
      'zip': instance.zip,
      'phone': instance.phone,
      'email': instance.email,
      'ein': instance.ein,
      'logoUrl': instance.logoUrl,
      'invoiceAccentColor': instance.invoiceAccentColor,
    };

InvoiceLineItemDetail _$InvoiceLineItemDetailFromJson(
        Map<String, dynamic> json) =>
    InvoiceLineItemDetail(
      id: json['id'] as String?,
      description: json['description'] as String?,
      quantity: (json['quantity'] as num?)?.toInt(),
      unitPriceInCents: (json['unitPriceInCents'] as num?)?.toInt(),
      amountInCents: (json['amountInCents'] as num?)?.toInt(),
      itemClass: json['itemClass'] as String?,
      taxRateApplied: json['taxRateApplied'] as num?,
      taxAmountInCents: (json['taxAmountInCents'] as num?)?.toInt(),
      visitId: json['visitId'] as String?,
    );

Map<String, dynamic> _$InvoiceLineItemDetailToJson(
        InvoiceLineItemDetail instance) =>
    <String, dynamic>{
      'id': instance.id,
      'description': instance.description,
      'quantity': instance.quantity,
      'unitPriceInCents': instance.unitPriceInCents,
      'amountInCents': instance.amountInCents,
      'itemClass': instance.itemClass,
      'taxRateApplied': instance.taxRateApplied,
      'taxAmountInCents': instance.taxAmountInCents,
      'visitId': instance.visitId,
    };

InvoiceLinkedVisit _$InvoiceLinkedVisitFromJson(Map<String, dynamic> json) =>
    InvoiceLinkedVisit(
      id: json['id'] as String?,
      date: json['date'] as String?,
      technicianName: json['technicianName'] as String?,
    );

Map<String, dynamic> _$InvoiceLinkedVisitToJson(InvoiceLinkedVisit instance) =>
    <String, dynamic>{
      'id': instance.id,
      'date': instance.date,
      'technicianName': instance.technicianName,
    };

InvoicePaymentOptions _$InvoicePaymentOptionsFromJson(
        Map<String, dynamic> json) =>
    InvoicePaymentOptions(
      payable: json['payable'] as bool?,
      online: json['online'] as bool?,
      options: (json['options'] as List<dynamic>?)
          ?.map((e) =>
              InvoicePaymentOptionItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      savedPaymentMethods: json['savedPaymentMethods'] as List<dynamic>?,
      howToPay: json['howToPay'] == null
          ? null
          : InvoiceHowToPay.fromJson(json['howToPay'] as Map<String, dynamic>),
      feeDisclosure: json['feeDisclosure'] as String?,
    );

Map<String, dynamic> _$InvoicePaymentOptionsToJson(
        InvoicePaymentOptions instance) =>
    <String, dynamic>{
      'payable': instance.payable,
      'online': instance.online,
      'options': instance.options?.map((e) => e.toJson()).toList(),
      'savedPaymentMethods': instance.savedPaymentMethods,
      'howToPay': instance.howToPay?.toJson(),
      'feeDisclosure': instance.feeDisclosure,
    };

InvoicePaymentOptionItem _$InvoicePaymentOptionItemFromJson(
        Map<String, dynamic> json) =>
    InvoicePaymentOptionItem(
      method: json['method'] as String?,
      label: json['label'] as String?,
      feeRateBps: (json['feeRateBps'] as num?)?.toInt(),
      estimatedFeeInCents: (json['estimatedFeeInCents'] as num?)?.toInt(),
      estimatedTotalInCents: (json['estimatedTotalInCents'] as num?)?.toInt(),
      note: json['note'] as String?,
    );

Map<String, dynamic> _$InvoicePaymentOptionItemToJson(
        InvoicePaymentOptionItem instance) =>
    <String, dynamic>{
      'method': instance.method,
      'label': instance.label,
      'feeRateBps': instance.feeRateBps,
      'estimatedFeeInCents': instance.estimatedFeeInCents,
      'estimatedTotalInCents': instance.estimatedTotalInCents,
      'note': instance.note,
    };

InvoiceHowToPay _$InvoiceHowToPayFromJson(Map<String, dynamic> json) =>
    InvoiceHowToPay(
      instructions: json['instructions'] as String?,
      companyName: json['companyName'] as String?,
      companyPhone: json['companyPhone'] as String?,
      mailingAddress: json['mailingAddress'] as String?,
      reference: json['reference'] as String?,
      note: json['note'] as String?,
    );

Map<String, dynamic> _$InvoiceHowToPayToJson(InvoiceHowToPay instance) =>
    <String, dynamic>{
      'instructions': instance.instructions,
      'companyName': instance.companyName,
      'companyPhone': instance.companyPhone,
      'mailingAddress': instance.mailingAddress,
      'reference': instance.reference,
      'note': instance.note,
    };
