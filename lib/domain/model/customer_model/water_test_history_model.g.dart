// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'water_test_history_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WaterTestHistoryResModel _$WaterTestHistoryResModelFromJson(
        Map<String, dynamic> json) =>
    WaterTestHistoryResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : WaterTestHistoryData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$WaterTestHistoryResModelToJson(
        WaterTestHistoryResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

WaterTestHistoryData _$WaterTestHistoryDataFromJson(
        Map<String, dynamic> json) =>
    WaterTestHistoryData(
      history: (json['history'] as List<dynamic>?)
          ?.map((e) => WaterTestHistoryItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$WaterTestHistoryDataToJson(
        WaterTestHistoryData instance) =>
    <String, dynamic>{
      'history': instance.history?.map((e) => e.toJson()).toList(),
    };

WaterTestHistoryItem _$WaterTestHistoryItemFromJson(
        Map<String, dynamic> json) =>
    WaterTestHistoryItem(
      date: json['date'] as String?,
      visitId: json['visitId'] as String?,
      values: json['values'] == null
          ? null
          : WaterTestValues.fromJson(json['values'] as Map<String, dynamic>),
      outOfRange: (json['outOfRange'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      status: json['status'] as String?,
    );

Map<String, dynamic> _$WaterTestHistoryItemToJson(
        WaterTestHistoryItem instance) =>
    <String, dynamic>{
      'date': instance.date,
      'visitId': instance.visitId,
      'values': instance.values?.toJson(),
      'outOfRange': instance.outOfRange,
      'status': instance.status,
    };

WaterTestValues _$WaterTestValuesFromJson(Map<String, dynamic> json) =>
    WaterTestValues(
      freeChlorine:
          WaterTestValues._readFreeChlorine(json, 'freeChlorine') as num?,
      ph: json['ph'] as num?,
      totalAlkalinity:
          WaterTestValues._readTotalAlkalinity(json, 'totalAlkalinity') as num?,
      calciumHardness:
          WaterTestValues._readCalciumHardness(json, 'calciumHardness') as num?,
      cya: json['cya'] as num?,
      salt: json['salt'] as num?,
      temperature: json['temperature'] as num?,
      filterPressure:
          WaterTestValues._readFilterPressure(json, 'filterPressure') as num?,
    );

Map<String, dynamic> _$WaterTestValuesToJson(WaterTestValues instance) =>
    <String, dynamic>{
      'freeChlorine': instance.freeChlorine,
      'ph': instance.ph,
      'totalAlkalinity': instance.totalAlkalinity,
      'calciumHardness': instance.calciumHardness,
      'cya': instance.cya,
      'salt': instance.salt,
      'temperature': instance.temperature,
      'filterPressure': instance.filterPressure,
    };
