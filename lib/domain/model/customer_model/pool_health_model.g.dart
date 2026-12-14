// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pool_health_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PoolHealthResModel _$PoolHealthResModelFromJson(Map<String, dynamic> json) =>
    PoolHealthResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : PoolHealthData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PoolHealthResModelToJson(PoolHealthResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

PoolHealthData _$PoolHealthDataFromJson(Map<String, dynamic> json) =>
    PoolHealthData(
      breakdown: json['breakdown'] == null
          ? null
          : PoolHealthBreakdown.fromJson(
              json['breakdown'] as Map<String, dynamic>),
      score: json['score'] as num?,
      status: json['status'] as String?,
      measuredAt: json['measuredAt'] as String?,
      readings: (json['readings'] as List<dynamic>?)
          ?.map(
              (e) => PoolHealthReadingModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      explanation: json['explanation'] as String?,
      pools: (json['pools'] as List<dynamic>?)
          ?.map((e) => PoolModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$PoolHealthDataToJson(PoolHealthData instance) =>
    <String, dynamic>{
      'breakdown': instance.breakdown?.toJson(),
      'score': instance.score,
      'status': instance.status,
      'measuredAt': instance.measuredAt,
      'readings': instance.readings?.map((e) => e.toJson()).toList(),
      'explanation': instance.explanation,
      'pools': instance.pools?.map((e) => e.toJson()).toList(),
    };

PoolHealthBreakdown _$PoolHealthBreakdownFromJson(Map<String, dynamic> json) =>
    PoolHealthBreakdown(
      chemistry: json['chemistry'] == null
          ? null
          : BreakdownItem.fromJson(json['chemistry'] as Map<String, dynamic>),
      equipment: json['equipment'] == null
          ? null
          : BreakdownItem.fromJson(json['equipment'] as Map<String, dynamic>),
      cleanliness: json['cleanliness'] == null
          ? null
          : BreakdownItem.fromJson(json['cleanliness'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PoolHealthBreakdownToJson(
        PoolHealthBreakdown instance) =>
    <String, dynamic>{
      'chemistry': instance.chemistry?.toJson(),
      'equipment': instance.equipment?.toJson(),
      'cleanliness': instance.cleanliness?.toJson(),
    };

BreakdownItem _$BreakdownItemFromJson(Map<String, dynamic> json) =>
    BreakdownItem(
      score: json['score'] as num?,
      basis: json['basis'] as String?,
    );

Map<String, dynamic> _$BreakdownItemToJson(BreakdownItem instance) =>
    <String, dynamic>{
      'score': instance.score,
      'basis': instance.basis,
    };

PoolHealthReadingModel _$PoolHealthReadingModelFromJson(
        Map<String, dynamic> json) =>
    PoolHealthReadingModel(
      parameterCode: json['parameterCode'] as String?,
      value: json['value'] as num?,
      unit: json['unit'] as String?,
      isOutOfRange: json['isOutOfRange'] as bool?,
      minNormal: json['minNormal'] as num?,
      maxNormal: json['maxNormal'] as num?,
      label: json['label'] as String?,
    );

Map<String, dynamic> _$PoolHealthReadingModelToJson(
        PoolHealthReadingModel instance) =>
    <String, dynamic>{
      'parameterCode': instance.parameterCode,
      'value': instance.value,
      'unit': instance.unit,
      'isOutOfRange': instance.isOutOfRange,
      'minNormal': instance.minNormal,
      'maxNormal': instance.maxNormal,
      'label': instance.label,
    };
