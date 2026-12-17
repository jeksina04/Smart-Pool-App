// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'payment_methods_model.g.dart';

@JsonSerializable(explicitToJson: true)
class PaymentMethodsModel {
  final bool? success;
  final String? message;
  final PaymentMethodsData? data;

  const PaymentMethodsModel({
    this.success,
    this.message,
    this.data,
  });

  factory PaymentMethodsModel.fromJson(
      Map<String, dynamic> json,
      ) => _$PaymentMethodsModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PaymentMethodsModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class PaymentMethodsData {
  @JsonKey(defaultValue: [])
  final List<PaymentMethodModel> paymentMethods;

  final PaymentMethodModel? paymentMethod;

  @JsonKey(defaultValue: false)
  final bool autoPayEnabled;

  const PaymentMethodsData({
    this.paymentMethods = const [],
    this.paymentMethod,
    this.autoPayEnabled = false,
  });

  factory PaymentMethodsData.fromJson(
      Map<String, dynamic> json,
      ) => _$PaymentMethodsDataFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PaymentMethodsDataToJson(this);
}

@JsonSerializable()
class PaymentMethodModel {
  final String? id;
  final String? type;
  final String? brand;
  final String? last4;
  final int? expMonth;
  final int? expYear;

  @JsonKey(defaultValue: false)
  final bool isDefault;

  @JsonKey(defaultValue: false)
  final bool autoPayEnabled;

  const PaymentMethodModel({
    this.id,
    this.type,
    this.brand,
    this.last4,
    this.expMonth,
    this.expYear,
    this.isDefault = false,
    this.autoPayEnabled = false,
  });

  factory PaymentMethodModel.fromJson(
      Map<String, dynamic> json,
      ) => _$PaymentMethodModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PaymentMethodModelToJson(this);
}