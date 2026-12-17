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