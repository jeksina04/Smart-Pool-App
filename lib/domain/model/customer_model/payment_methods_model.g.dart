// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_methods_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentMethodsModel _$PaymentMethodsModelFromJson(Map<String, dynamic> json) =>
    PaymentMethodsModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : PaymentMethodsData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PaymentMethodsModelToJson(
        PaymentMethodsModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

PaymentMethodsData _$PaymentMethodsDataFromJson(Map<String, dynamic> json) =>
    PaymentMethodsData(
      paymentMethods: (json['paymentMethods'] as List<dynamic>?)
              ?.map(
                  (e) => PaymentMethodModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      paymentMethod: json['paymentMethod'] == null
          ? null
          : PaymentMethodModel.fromJson(
              json['paymentMethod'] as Map<String, dynamic>),
      autoPayEnabled: json['autoPayEnabled'] as bool? ?? false,
    );

Map<String, dynamic> _$PaymentMethodsDataToJson(PaymentMethodsData instance) =>
    <String, dynamic>{
      'paymentMethods': instance.paymentMethods.map((e) => e.toJson()).toList(),
      'paymentMethod': instance.paymentMethod?.toJson(),
      'autoPayEnabled': instance.autoPayEnabled,
    };

PaymentMethodModel _$PaymentMethodModelFromJson(Map<String, dynamic> json) =>
    PaymentMethodModel(
      id: json['id'] as String?,
      type: json['type'] as String?,
      brand: json['brand'] as String?,
      last4: json['last4'] as String?,
      expMonth: (json['expMonth'] as num?)?.toInt(),
      expYear: (json['expYear'] as num?)?.toInt(),
      isDefault: json['isDefault'] as bool? ?? false,
      autoPayEnabled: json['autoPayEnabled'] as bool? ?? false,
    );

Map<String, dynamic> _$PaymentMethodModelToJson(PaymentMethodModel instance) =>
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
