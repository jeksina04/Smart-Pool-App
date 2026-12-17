// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quote_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuotesResModel _$QuotesResModelFromJson(Map<String, dynamic> json) =>
    QuotesResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : QuotesData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$QuotesResModelToJson(QuotesResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

QuotesData _$QuotesDataFromJson(Map<String, dynamic> json) => QuotesData(
      quotes: (json['quotes'] as List<dynamic>?)
              ?.map((e) => QuoteModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$QuotesDataToJson(QuotesData instance) =>
    <String, dynamic>{
      'quotes': instance.quotes.map((e) => e.toJson()).toList(),
    };

QuoteModel _$QuoteModelFromJson(Map<String, dynamic> json) => QuoteModel(
      id: json['id'] as String?,
      quoteNumber: json['quoteNumber'] as String?,
      title: json['title'] as String?,
      status: json['status'] as String?,
      kind: json['kind'] as String?,
      workType: json['workType'] as String?,
      quotedBy: json['quotedBy'] as String?,
      validUntil: json['validUntil'] as String?,
      scope:
          (json['scope'] as List<dynamic>?)?.map((e) => e as String).toList() ??
              const [],
      lineItems: (json['lineItems'] as List<dynamic>?)
              ?.map(
                  (e) => QuoteLineItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      subtotalInCents: (json['subtotalInCents'] as num?)?.toInt() ?? 0,
      taxInCents: (json['taxInCents'] as num?)?.toInt() ?? 0,
      totalInCents: (json['totalInCents'] as num?)?.toInt() ?? 0,
      depositRequiredInCents:
          (json['depositRequiredInCents'] as num?)?.toInt() ?? 0,
      workOrderId: json['workOrderId'] as String?,
      terms: json['terms'] == null
          ? null
          : QuoteTermsModel.fromJson(json['terms'] as Map<String, dynamic>),
      createdAt: json['createdAt'] as String?,
    );

Map<String, dynamic> _$QuoteModelToJson(QuoteModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'quoteNumber': instance.quoteNumber,
      'title': instance.title,
      'status': instance.status,
      'kind': instance.kind,
      'workType': instance.workType,
      'quotedBy': instance.quotedBy,
      'validUntil': instance.validUntil,
      'scope': instance.scope,
      'lineItems': instance.lineItems.map((e) => e.toJson()).toList(),
      'subtotalInCents': instance.subtotalInCents,
      'taxInCents': instance.taxInCents,
      'totalInCents': instance.totalInCents,
      'depositRequiredInCents': instance.depositRequiredInCents,
      'workOrderId': instance.workOrderId,
      'terms': instance.terms?.toJson(),
      'createdAt': instance.createdAt,
    };

QuoteLineItemModel _$QuoteLineItemModelFromJson(Map<String, dynamic> json) =>
    QuoteLineItemModel(
      description: json['description'] as String?,
      amountInCents: (json['amountInCents'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$QuoteLineItemModelToJson(QuoteLineItemModel instance) =>
    <String, dynamic>{
      'description': instance.description,
      'amountInCents': instance.amountInCents,
    };

QuoteTermsModel _$QuoteTermsModelFromJson(Map<String, dynamic> json) =>
    QuoteTermsModel(
      paymentTermsDays: (json['paymentTermsDays'] as num?)?.toInt() ?? 15,
      cancellationNoticeDays:
          (json['cancellationNoticeDays'] as num?)?.toInt() ?? 30,
    );

Map<String, dynamic> _$QuoteTermsModelToJson(QuoteTermsModel instance) =>
    <String, dynamic>{
      'paymentTermsDays': instance.paymentTermsDays,
      'cancellationNoticeDays': instance.cancellationNoticeDays,
    };

ApproveQuoteResModel _$ApproveQuoteResModelFromJson(
        Map<String, dynamic> json) =>
    ApproveQuoteResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : ApproveQuoteData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ApproveQuoteResModelToJson(
        ApproveQuoteResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

ApproveQuoteData _$ApproveQuoteDataFromJson(Map<String, dynamic> json) =>
    ApproveQuoteData(
      quote: json['quote'] == null
          ? null
          : QuoteModel.fromJson(json['quote'] as Map<String, dynamic>),
      workOrder: json['workOrder'],
      depositInvoice: json['depositInvoice'],
    );

Map<String, dynamic> _$ApproveQuoteDataToJson(ApproveQuoteData instance) =>
    <String, dynamic>{
      'quote': instance.quote,
      'workOrder': instance.workOrder,
      'depositInvoice': instance.depositInvoice,
    };

DeclineQuoteResModel _$DeclineQuoteResModelFromJson(
        Map<String, dynamic> json) =>
    DeclineQuoteResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : DeclineQuoteData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$DeclineQuoteResModelToJson(
        DeclineQuoteResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

DeclineQuoteData _$DeclineQuoteDataFromJson(Map<String, dynamic> json) =>
    DeclineQuoteData(
      quote: json['quote'] == null
          ? null
          : QuoteModel.fromJson(json['quote'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$DeclineQuoteDataToJson(DeclineQuoteData instance) =>
    <String, dynamic>{
      'quote': instance.quote,
    };
