// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'add_ons_model.g.dart';

@JsonSerializable(explicitToJson: true)
class AddOnsResModel {
  final bool? success;
  final String? message;
  final AddOnsData? data;

  const AddOnsResModel({this.success, this.message, this.data});

  factory AddOnsResModel.fromJson(Map<String, dynamic> json) => _$AddOnsResModelFromJson(json);
  Map<String, dynamic> toJson() => _$AddOnsResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class AddOnsData {
  final String? companyName;
  final List<AddOnItemModel> addOns;

  AddOnsData({
    this.companyName,
    this.addOns = const [],
  });

  factory AddOnsData.fromJson(Map<String, dynamic> json) => _$AddOnsDataFromJson(json);
  Map<String, dynamic> toJson() => _$AddOnsDataToJson(this);
}

@JsonSerializable()
class AddOnItemModel {
  final String? id;
  final String? name;
  final String? description;
  final String? summary;
  final String? durationLabel;
  final List<String> includes;
  final int? recommendedEveryMonths;
  final String? pricing; // 'fixed' | 'quote'
  final int? priceInCents;
  final int? fromPriceInCents;
  final int? photosRequired;
  final bool buyable;
  final dynamic discount;
  final int? discountedPriceInCents;

  const AddOnItemModel({
    this.id,
    this.name,
    this.description,
    this.summary,
    this.durationLabel,
    this.includes = const [],
    this.recommendedEveryMonths,
    this.pricing,
    this.priceInCents,
    this.fromPriceInCents,
    this.photosRequired,
    this.buyable = false,
    this.discount,
    this.discountedPriceInCents,
  });

  factory AddOnItemModel.fromJson(Map<String, dynamic> json) => _$AddOnItemModelFromJson(json);
  Map<String, dynamic> toJson() => _$AddOnItemModelToJson(this);

  String get formattedPrice {
    if (discountedPriceInCents != null) {
      return "\$${(discountedPriceInCents! / 100).toStringAsFixed(0)}";
    }
    if (priceInCents != null) {
      return "\$${(priceInCents! / 100).toStringAsFixed(0)}";
    }
    if (fromPriceInCents != null) {
      return "from \$${(fromPriceInCents! / 100).toStringAsFixed(0)}";
    }
    return "Quote";
  }
}

@JsonSerializable(explicitToJson: true)
class AddOnDetailResModel {
  final bool? success;
  final String? message;
  final AddOnDetailData? data;

  const AddOnDetailResModel({this.success, this.message, this.data});

  factory AddOnDetailResModel.fromJson(Map<String, dynamic> json) => _$AddOnDetailResModelFromJson(json);
  Map<String, dynamic> toJson() => _$AddOnDetailResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class AddOnDetailData {
  final AddOnItemModel? addOn;
  final String? lastDoneAt;

  AddOnDetailData({this.addOn, this.lastDoneAt});

  factory AddOnDetailData.fromJson(Map<String, dynamic> json) => _$AddOnDetailDataFromJson(json);
  Map<String, dynamic> toJson() => _$AddOnDetailDataToJson(this);
}

/*class AddOnsResModel {
  final bool? success;
  final String? message;
  final AddOnsData? data;

  AddOnsResModel({this.success, this.message, this.data});

  factory AddOnsResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return AddOnsResModel();
    return AddOnsResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null ? AddOnsData.fromJson(json['data']) : null,
    );
  }
}

class AddOnsData {
  final String? companyName;
  final List<AddOnItemModel> addOns;

  AddOnsData({
    this.companyName,
    this.addOns = const [],
  });

  factory AddOnsData.fromJson(Map<String, dynamic> json) {
    return AddOnsData(
      companyName: json['companyName'] as String?,
      addOns: json['addOns'] != null
          ? (json['addOns'] as List)
          .map((i) => AddOnItemModel.fromJson(i))
          .toList()
          : [],
    );
  }
}

class AddOnItemModel {
  final String? id;
  final String? name;
  final String? description;
  final String? summary;
  final String? durationLabel;
  final List<String> includes;
  final int? recommendedEveryMonths;
  final String? pricing; // 'fixed' | 'quote'
  final int? priceInCents;
  final int? fromPriceInCents;
  final int? photosRequired;
  final bool buyable;
  final dynamic discount;
  final int? discountedPriceInCents;

  AddOnItemModel({
    this.id,
    this.name,
    this.description,
    this.summary,
    this.durationLabel,
    this.includes = const [],
    this.recommendedEveryMonths,
    this.pricing,
    this.priceInCents,
    this.fromPriceInCents,
    this.photosRequired,
    this.buyable = false,
    this.discount,
    this.discountedPriceInCents,
  });

  factory AddOnItemModel.fromJson(Map<String, dynamic> json) {
    return AddOnItemModel(
      id: json['id']?.toString(),
      name: json['name'] as String?,
      description: json['description'] as String?,
      summary: json['summary'] as String?,
      durationLabel: json['durationLabel'] as String?,
      includes: json['includes'] != null
          ? (json['includes'] as List).map((e) => e.toString()).toList()
          : [],
      recommendedEveryMonths: json['recommendedEveryMonths'] as int?,
      pricing: json['pricing'] as String?,
      priceInCents: json['priceInCents'] as int?,
      fromPriceInCents: json['fromPriceInCents'] as int?,
      photosRequired: json['photosRequired'] as int?,
      buyable: json['buyable'] as bool? ?? false,
      discount: json['discount'],
      discountedPriceInCents: json['discountedPriceInCents'] as int?,
    );
  }

  /// Helper to format price string for UI display
  String get formattedPrice {
    if (discountedPriceInCents != null) {
      return "\$${(discountedPriceInCents! / 100).toStringAsFixed(0)}";
    }
    if (priceInCents != null) {
      return "\$${(priceInCents! / 100).toStringAsFixed(0)}";
    }
    if (fromPriceInCents != null) {
      return "from \$${(fromPriceInCents! / 100).toStringAsFixed(0)}";
    }
    return "Quote";
  }
}

class AddOnDetailResModel {
  final bool? success;
  final String? message;
  final AddOnDetailData? data;

  AddOnDetailResModel({this.success, this.message, this.data});

  factory AddOnDetailResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return AddOnDetailResModel();
    return AddOnDetailResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null ? AddOnDetailData.fromJson(json['data']) : null,
    );
  }
}

class AddOnDetailData {
  final AddOnItemModel? addOn;
  final String? lastDoneAt;

  AddOnDetailData({this.addOn, this.lastDoneAt});

  factory AddOnDetailData.fromJson(Map<String, dynamic> json) {
    return AddOnDetailData(
      addOn: json['addOn'] != null ? AddOnItemModel.fromJson(json['addOn']) : null,
      lastDoneAt: json['lastDoneAt'] as String?,
    );
  }
}*/