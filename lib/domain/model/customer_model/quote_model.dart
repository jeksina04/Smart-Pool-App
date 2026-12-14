// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'quote_model.g.dart';

@JsonSerializable(explicitToJson: true)
class QuotesResModel {
  final bool? success;
  final String? message;
  final QuotesData? data;

  const QuotesResModel({this.success, this.message, this.data});

  factory QuotesResModel.fromJson(Map<String, dynamic> json) => _$QuotesResModelFromJson(json);
  Map<String, dynamic> toJson() => _$QuotesResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class QuotesData {
  final List<QuoteModel> quotes;

  const QuotesData({this.quotes = const []});

  factory QuotesData.fromJson(Map<String, dynamic> json) => _$QuotesDataFromJson(json);
  Map<String, dynamic> toJson() => _$QuotesDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class QuoteModel {
  final String? id;
  final String? quoteNumber;
  final String? title;
  final String? status;
  final String? kind; // 'weekly' | 'one_off'
  final String? workType;
  final String? quotedBy;
  final String? validUntil;
  final List<String> scope;
  final List<QuoteLineItemModel> lineItems;
  final int subtotalInCents;
  final int taxInCents;
  final int totalInCents;
  final int depositRequiredInCents;
  final String? workOrderId;
  final QuoteTermsModel? terms;
  final String? createdAt;

  const QuoteModel({
    this.id,
    this.quoteNumber,
    this.title,
    this.status,
    this.kind,
    this.workType,
    this.quotedBy,
    this.validUntil,
    this.scope = const [],
    this.lineItems = const [],
    this.subtotalInCents = 0,
    this.taxInCents = 0,
    this.totalInCents = 0,
    this.depositRequiredInCents = 0,
    this.workOrderId,
    this.terms,
    this.createdAt,
  });

  factory QuoteModel.fromJson(Map<String, dynamic> json) => _$QuoteModelFromJson(json);
  Map<String, dynamic> toJson() => _$QuoteModelToJson(this);

  bool get isRecurring => kind == 'weekly';
  String get formattedTotal => "\$${(totalInCents / 100.0).toStringAsFixed(2)}";
}

@JsonSerializable()
class QuoteLineItemModel {
  final String? description;
  final int amountInCents;

  const QuoteLineItemModel({this.description, this.amountInCents = 0});

  factory QuoteLineItemModel.fromJson(Map<String, dynamic> json) => _$QuoteLineItemModelFromJson(json);
  Map<String, dynamic> toJson() => _$QuoteLineItemModelToJson(this);

  String get formattedAmount => "\$${(amountInCents / 100.0).toStringAsFixed(2)}";
}

@JsonSerializable()
class QuoteTermsModel {
  final int paymentTermsDays;
  final int cancellationNoticeDays;

  const QuoteTermsModel({this.paymentTermsDays = 15, this.cancellationNoticeDays = 30});

  factory QuoteTermsModel.fromJson(Map<String, dynamic> json) => _$QuoteTermsModelFromJson(json);
  Map<String, dynamic> toJson() => _$QuoteTermsModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ApproveQuoteResModel {
  final bool? success;
  final String? message;
  final ApproveQuoteData? data;

  const ApproveQuoteResModel({this.success, this.message, this.data});

  factory ApproveQuoteResModel.fromJson(Map<String, dynamic> json) => _$ApproveQuoteResModelFromJson(json);
  Map<String, dynamic> toJson() => _$ApproveQuoteResModelToJson(this);
}

@JsonSerializable()
class ApproveQuoteData {
  final QuoteModel? quote;
  final dynamic workOrder;
  final dynamic depositInvoice;

  const ApproveQuoteData({this.quote, this.workOrder, this.depositInvoice});

  factory ApproveQuoteData.fromJson(Map<String, dynamic> json) => _$ApproveQuoteDataFromJson(json);
  Map<String, dynamic> toJson() => _$ApproveQuoteDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class DeclineQuoteResModel {
  final bool? success;
  final String? message;
  final DeclineQuoteData? data;

  const DeclineQuoteResModel({this.success, this.message, this.data});

  factory DeclineQuoteResModel.fromJson(Map<String, dynamic> json) => _$DeclineQuoteResModelFromJson(json);
  Map<String, dynamic> toJson() => _$DeclineQuoteResModelToJson(this);
}

@JsonSerializable()
class DeclineQuoteData {
  final QuoteModel? quote;

  const DeclineQuoteData({this.quote});

  factory DeclineQuoteData.fromJson(Map<String, dynamic> json) => _$DeclineQuoteDataFromJson(json);
  Map<String, dynamic> toJson() => _$DeclineQuoteDataToJson(this);
}

/*class QuotesResModel {
  final bool? success;
  final String? message;
  final QuotesData? data;

  QuotesResModel({this.success, this.message, this.data});

  factory QuotesResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return QuotesResModel();
    return QuotesResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null ? QuotesData.fromJson(json['data']) : null,
    );
  }
}

class QuotesData {
  final List<QuoteModel> quotes;

  QuotesData({this.quotes = const []});

  factory QuotesData.fromJson(Map<String, dynamic> json) {
    return QuotesData(
      quotes: json['quotes'] != null
          ? (json['quotes'] as List).map((i) => QuoteModel.fromJson(i)).toList()
          : [],
    );
  }
}

class QuoteModel {
  final String? id;
  final String? quoteNumber;
  final String? title;
  final String? status;
  final String? kind; // 'weekly' | 'one_off'
  final String? workType;
  final String? quotedBy;
  final String? validUntil;
  final List<String> scope;
  final List<QuoteLineItemModel> lineItems;
  final int subtotalInCents;
  final int taxInCents;
  final int totalInCents;
  final int depositRequiredInCents;
  final String? workOrderId;
  final QuoteTermsModel? terms;
  final String? createdAt;

  QuoteModel({
    this.id,
    this.quoteNumber,
    this.title,
    this.status,
    this.kind,
    this.workType,
    this.quotedBy,
    this.validUntil,
    this.scope = const [],
    this.lineItems = const [],
    this.subtotalInCents = 0,
    this.taxInCents = 0,
    this.totalInCents = 0,
    this.depositRequiredInCents = 0,
    this.workOrderId,
    this.terms,
    this.createdAt,
  });

  factory QuoteModel.fromJson(Map<String, dynamic> json) {
    return QuoteModel(
      id: json['id']?.toString(),
      quoteNumber: json['quoteNumber'] as String?,
      title: json['title'] as String?,
      status: json['status'] as String?,
      kind: json['kind'] as String?,
      workType: json['workType'] as String?,
      quotedBy: json['quotedBy'] as String?,
      validUntil: json['validUntil'] as String?,
      scope: json['scope'] != null
          ? (json['scope'] as List).map((e) => e.toString()).toList()
          : [],
      lineItems: json['lineItems'] != null
          ? (json['lineItems'] as List).map((i) => QuoteLineItemModel.fromJson(i)).toList()
          : [],
      subtotalInCents: json['subtotalInCents'] as int? ?? 0,
      taxInCents: json['taxInCents'] as int? ?? 0,
      totalInCents: json['totalInCents'] as int? ?? 0,
      depositRequiredInCents: json['depositRequiredInCents'] as int? ?? 0,
      workOrderId: json['workOrderId']?.toString(),
      terms: json['terms'] != null ? QuoteTermsModel.fromJson(json['terms']) : null,
      createdAt: json['createdAt'] as String?,
    );
  }

  bool get isRecurring => kind == 'weekly';
  String get formattedTotal => "\$${(totalInCents / 100.0).toStringAsFixed(2)}";
}

class QuoteLineItemModel {
  final String? description;
  final int amountInCents;

  QuoteLineItemModel({this.description, this.amountInCents = 0});

  factory QuoteLineItemModel.fromJson(Map<String, dynamic> json) {
    return QuoteLineItemModel(
      description: json['description'] as String?,
      amountInCents: json['amountInCents'] as int? ?? 0,
    );
  }

  String get formattedAmount => "\$${(amountInCents / 100.0).toStringAsFixed(2)}";
}

class QuoteTermsModel {
  final int paymentTermsDays;
  final int cancellationNoticeDays;

  QuoteTermsModel({this.paymentTermsDays = 15, this.cancellationNoticeDays = 30});

  factory QuoteTermsModel.fromJson(Map<String, dynamic> json) {
    return QuoteTermsModel(
      paymentTermsDays: json['paymentTermsDays'] as int? ?? 15,
      cancellationNoticeDays: json['cancellationNoticeDays'] as int? ?? 30,
    );
  }
}

class ApproveQuoteResModel {
  final bool? success;
  final String? message;
  final ApproveQuoteData? data;

  ApproveQuoteResModel({this.success, this.message, this.data});

  factory ApproveQuoteResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return ApproveQuoteResModel();
    return ApproveQuoteResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null ? ApproveQuoteData.fromJson(json['data']) : null,
    );
  }
}

class ApproveQuoteData {
  final QuoteModel? quote;
  final dynamic workOrder;
  final dynamic depositInvoice;

  ApproveQuoteData({this.quote, this.workOrder, this.depositInvoice});

  factory ApproveQuoteData.fromJson(Map<String, dynamic> json) {
    return ApproveQuoteData(
      quote: json['quote'] != null ? QuoteModel.fromJson(json['quote']) : null,
      workOrder: json['workOrder'],
      depositInvoice: json['depositInvoice'],
    );
  }
}

class DeclineQuoteResModel {
  final bool? success;
  final String? message;
  final DeclineQuoteData? data;

  DeclineQuoteResModel({this.success, this.message, this.data});

  factory DeclineQuoteResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return DeclineQuoteResModel();
    return DeclineQuoteResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null ? DeclineQuoteData.fromJson(json['data']) : null,
    );
  }
}

class DeclineQuoteData {
  final QuoteModel? quote;

  DeclineQuoteData({this.quote});

  factory DeclineQuoteData.fromJson(Map<String, dynamic> json) {
    return DeclineQuoteData(
      quote: json['quote'] != null ? QuoteModel.fromJson(json['quote']) : null,
    );
  }
}*/