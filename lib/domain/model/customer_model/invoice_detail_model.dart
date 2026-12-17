// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'invoice_detail_model.g.dart';

@JsonSerializable(explicitToJson: true)
class InvoiceDetailResModel {
  final bool? success;
  final String? message;
  final InvoiceDetailData? data;

  InvoiceDetailResModel({this.success, this.message, this.data});

  factory InvoiceDetailResModel.fromJson(Map<String, dynamic> json) =>
      _$InvoiceDetailResModelFromJson(json);

  Map<String, dynamic> toJson() => _$InvoiceDetailResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class InvoiceDetailData {
  final InvoiceDetailInfo? invoice;
  final List<InvoiceLineItemDetail>? lines;
  final InvoiceLinkedVisit? linkedVisit;
  final List<dynamic>? payments;
  final InvoicePaymentOptions? paymentOptions;
  final String? payLinkUrl;

  InvoiceDetailData({
    this.invoice,
    this.lines,
    this.linkedVisit,
    this.payments,
    this.paymentOptions,
    this.payLinkUrl,
  });

  factory InvoiceDetailData.fromJson(Map<String, dynamic> json) =>
      _$InvoiceDetailDataFromJson(json);

  Map<String, dynamic> toJson() => _$InvoiceDetailDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class InvoiceDetailInfo {
  final String? id;
  final int? invoiceNumber;
  final String? invoiceNumberFormatted;
  final String? status;
  final String? issueDate;
  final String? dueDate;
  final int? subtotalInCents;
  final int? taxInCents;
  final int? totalInCents;
  final int? amountPaidInCents;
  final int? balanceDueInCents;
  final String? billedTo;
  final InvoiceLetterhead? letterhead;

  InvoiceDetailInfo({
    this.id,
    this.invoiceNumber,
    this.invoiceNumberFormatted,
    this.status,
    this.issueDate,
    this.dueDate,
    this.subtotalInCents,
    this.taxInCents,
    this.totalInCents,
    this.amountPaidInCents,
    this.balanceDueInCents,
    this.billedTo,
    this.letterhead,
  });

  factory InvoiceDetailInfo.fromJson(Map<String, dynamic> json) =>
      _$InvoiceDetailInfoFromJson(json);

  Map<String, dynamic> toJson() => _$InvoiceDetailInfoToJson(this);

  String get formattedTotal {
    final cents = totalInCents ?? 0;
    return '\$${(cents / 100.0).toStringAsFixed(2)}';
  }

  String get formattedTax {
    final cents = taxInCents ?? 0;
    return '\$${(cents / 100.0).toStringAsFixed(2)}';
  }

  String get formattedBalanceDue {
    final cents = balanceDueInCents ?? totalInCents ?? 0;
    return '\$${(cents / 100.0).toStringAsFixed(2)}';
  }

  String get formattedIssueDate {
    if (issueDate == null) return '';
    try {
      final dt = DateTime.parse(issueDate!);
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return issueDate!;
    }
  }

  String get formattedDueDate {
    if (dueDate == null) return '';
    try {
      final dt = DateTime.parse(dueDate!);
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return dueDate!;
    }
  }

  bool get isPaid => status == 'paid';
}

@JsonSerializable()
class InvoiceLetterhead {
  final String? tradingName;
  final String? legalName;
  final String? addressLine1;
  final String? city;
  final String? state;
  final String? zip;
  final String? phone;
  final String? email;
  final String? ein;
  final String? logoUrl;
  final String? invoiceAccentColor;

  InvoiceLetterhead({
    this.tradingName,
    this.legalName,
    this.addressLine1,
    this.city,
    this.state,
    this.zip,
    this.phone,
    this.email,
    this.ein,
    this.logoUrl,
    this.invoiceAccentColor,
  });

  factory InvoiceLetterhead.fromJson(Map<String, dynamic> json) =>
      _$InvoiceLetterheadFromJson(json);

  Map<String, dynamic> toJson() => _$InvoiceLetterheadToJson(this);
}

@JsonSerializable()
class InvoiceLineItemDetail {
  final String? id;
  final String? description;
  final int? quantity;
  final int? unitPriceInCents;
  final int? amountInCents;
  final String? itemClass;
  final num? taxRateApplied;
  final int? taxAmountInCents;
  final String? visitId;

  InvoiceLineItemDetail({
    this.id,
    this.description,
    this.quantity,
    this.unitPriceInCents,
    this.amountInCents,
    this.itemClass,
    this.taxRateApplied,
    this.taxAmountInCents,
    this.visitId,
  });

  factory InvoiceLineItemDetail.fromJson(Map<String, dynamic> json) =>
      _$InvoiceLineItemDetailFromJson(json);

  Map<String, dynamic> toJson() => _$InvoiceLineItemDetailToJson(this);

  String get formattedAmount {
    final cents = amountInCents ?? 0;
    return '\$${(cents / 100.0).toStringAsFixed(2)}';
  }
}

@JsonSerializable()
class InvoiceLinkedVisit {
  final String? id;
  final String? date;
  final String? technicianName;

  InvoiceLinkedVisit({this.id, this.date, this.technicianName});

  factory InvoiceLinkedVisit.fromJson(Map<String, dynamic> json) =>
      _$InvoiceLinkedVisitFromJson(json);

  Map<String, dynamic> toJson() => _$InvoiceLinkedVisitToJson(this);

  String get formattedDate {
    if (date == null) return '';
    try {
      final dt = DateTime.parse(date!);
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${dt.day} ${months[dt.month - 1]}';
    } catch (_) {
      return date!;
    }
  }
}

@JsonSerializable(explicitToJson: true)
class InvoicePaymentOptions {
  final bool? payable;
  final bool? online;
  final List<InvoicePaymentOptionItem>? options;
  final List<dynamic>? savedPaymentMethods;
  final InvoiceHowToPay? howToPay;
  final String? feeDisclosure;

  InvoicePaymentOptions({
    this.payable,
    this.online,
    this.options,
    this.savedPaymentMethods,
    this.howToPay,
    this.feeDisclosure,
  });

  factory InvoicePaymentOptions.fromJson(Map<String, dynamic> json) =>
      _$InvoicePaymentOptionsFromJson(json);

  Map<String, dynamic> toJson() => _$InvoicePaymentOptionsToJson(this);
}

@JsonSerializable()
class InvoicePaymentOptionItem {
  final String? method;
  final String? label;
  final int? feeRateBps;
  final int? estimatedFeeInCents;
  final int? estimatedTotalInCents;
  final String? note;

  InvoicePaymentOptionItem({
    this.method,
    this.label,
    this.feeRateBps,
    this.estimatedFeeInCents,
    this.estimatedTotalInCents,
    this.note,
  });

  factory InvoicePaymentOptionItem.fromJson(Map<String, dynamic> json) =>
      _$InvoicePaymentOptionItemFromJson(json);

  Map<String, dynamic> toJson() => _$InvoicePaymentOptionItemToJson(this);

  String get formattedEstimatedTotal {
    final cents = estimatedTotalInCents ?? 0;
    return '\$${(cents / 100.0).toStringAsFixed(2)}';
  }

  String get formattedEstimatedFee {
    final feeCents = estimatedFeeInCents ?? 0;
    if (feeCents == 0) return 'No fee';
    final feeDollars = (feeCents / 100.0).toStringAsFixed(2);
    final rate = (feeRateBps ?? 0) / 100.0;
    return '${rate}% fee · \$$feeDollars';
  }
}

@JsonSerializable()
class InvoiceHowToPay {
  final String? instructions;
  final String? companyName;
  final String? companyPhone;
  final String? mailingAddress;
  final String? reference;
  final String? note;

  InvoiceHowToPay({
    this.instructions,
    this.companyName,
    this.companyPhone,
    this.mailingAddress,
    this.reference,
    this.note,
  });

  factory InvoiceHowToPay.fromJson(Map<String, dynamic> json) =>
      _$InvoiceHowToPayFromJson(json);

  Map<String, dynamic> toJson() => _$InvoiceHowToPayToJson(this);
}