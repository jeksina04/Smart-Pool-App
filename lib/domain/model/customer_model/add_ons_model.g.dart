// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_ons_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddOnsResModel _$AddOnsResModelFromJson(Map<String, dynamic> json) =>
    AddOnsResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : AddOnsData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AddOnsResModelToJson(AddOnsResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

AddOnsData _$AddOnsDataFromJson(Map<String, dynamic> json) => AddOnsData(
      companyName: json['companyName'] as String?,
      addOns: (json['addOns'] as List<dynamic>?)
              ?.map((e) => AddOnItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$AddOnsDataToJson(AddOnsData instance) =>
    <String, dynamic>{
      'companyName': instance.companyName,
      'addOns': instance.addOns.map((e) => e.toJson()).toList(),
    };

AddOnItemModel _$AddOnItemModelFromJson(Map<String, dynamic> json) =>
    AddOnItemModel(
      id: json['id'] as String?,
      name: json['name'] as String?,
      description: json['description'] as String?,
      summary: json['summary'] as String?,
      durationLabel: json['durationLabel'] as String?,
      includes: (json['includes'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      recommendedEveryMonths: (json['recommendedEveryMonths'] as num?)?.toInt(),
      pricing: json['pricing'] as String?,
      priceInCents: (json['priceInCents'] as num?)?.toInt(),
      fromPriceInCents: (json['fromPriceInCents'] as num?)?.toInt(),
      photosRequired: (json['photosRequired'] as num?)?.toInt(),
      buyable: json['buyable'] as bool? ?? false,
      discount: json['discount'],
      discountedPriceInCents: (json['discountedPriceInCents'] as num?)?.toInt(),
    );

Map<String, dynamic> _$AddOnItemModelToJson(AddOnItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'summary': instance.summary,
      'durationLabel': instance.durationLabel,
      'includes': instance.includes,
      'recommendedEveryMonths': instance.recommendedEveryMonths,
      'pricing': instance.pricing,
      'priceInCents': instance.priceInCents,
      'fromPriceInCents': instance.fromPriceInCents,
      'photosRequired': instance.photosRequired,
      'buyable': instance.buyable,
      'discount': instance.discount,
      'discountedPriceInCents': instance.discountedPriceInCents,
    };

AddOnDetailResModel _$AddOnDetailResModelFromJson(Map<String, dynamic> json) =>
    AddOnDetailResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : AddOnDetailData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AddOnDetailResModelToJson(
        AddOnDetailResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

AddOnDetailData _$AddOnDetailDataFromJson(Map<String, dynamic> json) =>
    AddOnDetailData(
      addOn: json['addOn'] == null
          ? null
          : AddOnItemModel.fromJson(json['addOn'] as Map<String, dynamic>),
      lastDoneAt: json['lastDoneAt'] as String?,
    );

Map<String, dynamic> _$AddOnDetailDataToJson(AddOnDetailData instance) =>
    <String, dynamic>{
      'addOn': instance.addOn?.toJson(),
      'lastDoneAt': instance.lastDoneAt,
    };
