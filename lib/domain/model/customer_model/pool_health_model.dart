// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

import 'customer_home_model.dart';
part 'pool_health_model.g.dart';

@JsonSerializable(explicitToJson: true)
class PoolHealthResModel {
  final bool? success;
  final String? message;
  final PoolHealthData? data;

  PoolHealthResModel({this.success, this.message, this.data});

  factory PoolHealthResModel.fromJson(Map<String, dynamic> json) => _$PoolHealthResModelFromJson(json);
  Map<String, dynamic> toJson() => _$PoolHealthResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class PoolHealthData {
  final PoolHealthBreakdown? breakdown;
  final num? score;
  final String? status;
  final String? measuredAt;
  final List<PoolHealthReadingModel>? readings;
  final String? explanation;
  final List<PoolModel>? pools;

  PoolHealthData({
    this.breakdown,
    this.score,
    this.status,
    this.measuredAt,
    this.readings,
    this.explanation,
    this.pools,
  });

  factory PoolHealthData.fromJson(Map<String, dynamic> json) => _$PoolHealthDataFromJson(json);
  Map<String, dynamic> toJson() => _$PoolHealthDataToJson(this);

  bool get isNewCustomer => score == null;
}

@JsonSerializable(explicitToJson: true)
class PoolHealthBreakdown {
  final BreakdownItem? chemistry;
  final BreakdownItem? equipment;
  final BreakdownItem? cleanliness;

  PoolHealthBreakdown({this.chemistry, this.equipment, this.cleanliness});

  factory PoolHealthBreakdown.fromJson(Map<String, dynamic> json) => _$PoolHealthBreakdownFromJson(json);
  Map<String, dynamic> toJson() => _$PoolHealthBreakdownToJson(this);
}

@JsonSerializable(explicitToJson: true)
class BreakdownItem {
  final num? score;
  final String? basis;

  BreakdownItem({this.score, this.basis});

  factory BreakdownItem.fromJson(Map<String, dynamic> json) => _$BreakdownItemFromJson(json);
  Map<String, dynamic> toJson() => _$BreakdownItemToJson(this);
}

@JsonSerializable(explicitToJson: true)
class PoolHealthReadingModel {
  final String? parameterCode;
  final num? value;
  final String? unit;
  final bool? isOutOfRange;
  final num? minNormal;
  final num? maxNormal;
  final String? label;

  PoolHealthReadingModel({
    this.parameterCode,
    this.value,
    this.unit,
    this.isOutOfRange,
    this.minNormal,
    this.maxNormal,
    this.label,
  });

  factory PoolHealthReadingModel.fromJson(Map<String, dynamic> json) => _$PoolHealthReadingModelFromJson(json);
  Map<String, dynamic> toJson() => _$PoolHealthReadingModelToJson(this);
}