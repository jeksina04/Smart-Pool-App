// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'water_test_history_model.g.dart';

@JsonSerializable(explicitToJson: true)
class WaterTestHistoryResModel {
  final bool? success;
  final String? message;
  final WaterTestHistoryData? data;

  WaterTestHistoryResModel({this.success, this.message, this.data});

  factory WaterTestHistoryResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return WaterTestHistoryResModel();
    }
    return _$WaterTestHistoryResModelFromJson(json);
  }
  Map<String, dynamic> toJson() => _$WaterTestHistoryResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class WaterTestHistoryData {
  final List<WaterTestHistoryItem>? history;

  WaterTestHistoryData({this.history});

  factory WaterTestHistoryData.fromJson(Map<String, dynamic> json) => _$WaterTestHistoryDataFromJson(json);
  Map<String, dynamic> toJson() => _$WaterTestHistoryDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class WaterTestHistoryItem {
  final String? date;
  final String? visitId;
  final WaterTestValues? values;
  final List<String>? outOfRange;
  final String? status;

  WaterTestHistoryItem({
    this.date,
    this.visitId,
    this.values,
    this.outOfRange,
    this.status,
  });

  factory WaterTestHistoryItem.fromJson(Map<String, dynamic> json) => _$WaterTestHistoryItemFromJson(json);
  Map<String, dynamic> toJson() => _$WaterTestHistoryItemToJson(this);

  bool get isNormal => outOfRange == null || outOfRange!.isEmpty;
}

@JsonSerializable(explicitToJson: true)
class WaterTestValues {
  @JsonKey(readValue: _readFreeChlorine)
  final num? freeChlorine;

  final num? ph;

  @JsonKey(readValue: _readTotalAlkalinity)
  final num? totalAlkalinity;

  @JsonKey(readValue: _readCalciumHardness)
  final num? calciumHardness;

  final num? cya;
  final num? salt;
  final num? temperature;

  @JsonKey(readValue: _readFilterPressure)
  final num? filterPressure;

  const WaterTestValues({
    this.freeChlorine,
    this.ph,
    this.totalAlkalinity,
    this.calciumHardness,
    this.cya,
    this.salt,
    this.temperature,
    this.filterPressure,
  });

  factory WaterTestValues.fromJson(Map<String, dynamic> json) => _$WaterTestValuesFromJson(json);
  Map<String, dynamic> toJson() => _$WaterTestValuesToJson(this);

  static Object? _readFreeChlorine(Map json, String key) =>
      json['free_chlorine'] ?? json['freeChlorine'] ?? json['chlorine'];

  static Object? _readTotalAlkalinity(Map json, String key) =>
      json['total_alkalinity'] ?? json['totalAlkalinity'];

  static Object? _readCalciumHardness(Map json, String key) =>
      json['calcium_hardness'] ?? json['calciumHardness'];

  static Object? _readFilterPressure(Map json, String key) =>
      json['filter_pressure'] ?? json['filterPressure'];

  /// Helper to convert non-null values into displayable chip strings
  List<String> toChipLabels() {
    final chips = <String>[];
    if (freeChlorine != null) chips.add('FC $freeChlorine');
    if (ph != null) chips.add('pH $ph');
    if (totalAlkalinity != null) chips.add('TA $totalAlkalinity');
    if (cya != null) chips.add('CYA $cya');
    if (salt != null) chips.add('Salt $salt');
    if (calciumHardness != null) chips.add('CH $calciumHardness');
    if (temperature != null) chips.add('Temp $temperature°');
    if (filterPressure != null) chips.add('FP $filterPressure');
    return chips;
  }
}

/*class WaterTestHistoryResModel {
  final bool? success;
  final String? message;
  final WaterTestHistoryData? data;

  WaterTestHistoryResModel({this.success, this.message, this.data});

  factory WaterTestHistoryResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return WaterTestHistoryResModel();
    return WaterTestHistoryResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null ? WaterTestHistoryData.fromJson(json['data']) : null,
    );
  }
}

class WaterTestHistoryData {
  final List<WaterTestHistoryItem>? history;

  WaterTestHistoryData({this.history});

  factory WaterTestHistoryData.fromJson(Map<String, dynamic> json) =>
      WaterTestHistoryData(
        history: json['history'] != null
            ? (json['history'] as List)
            .map((i) => WaterTestHistoryItem.fromJson(i))
            .toList()
            : [],
      );
}

class WaterTestHistoryItem {
  final String? date;
  final String? visitId;
  final WaterTestValues? values;
  final List<String>? outOfRange;
  final String? status;

  WaterTestHistoryItem({
    this.date,
    this.visitId,
    this.values,
    this.outOfRange,
    this.status,
  });

  factory WaterTestHistoryItem.fromJson(Map<String, dynamic> json) =>
      WaterTestHistoryItem(
        date: json['date'] as String?,
        visitId: json['visitId'] as String?,
        values: json['values'] != null
            ? WaterTestValues.fromJson(json['values'])
            : null,
        outOfRange: json['outOfRange'] != null
            ? List<String>.from(json['outOfRange'])
            : [],
        status: json['status'] as String?,
      );

  bool get isNormal => outOfRange == null || outOfRange!.isEmpty;
}

class WaterTestValues {
  final num? freeChlorine;
  final num? ph;
  final num? totalAlkalinity;
  final num? calciumHardness;
  final num? cya;
  final num? salt;
  final num? temperature;
  final num? filterPressure;

  WaterTestValues({
    this.freeChlorine,
    this.ph,
    this.totalAlkalinity,
    this.calciumHardness,
    this.cya,
    this.salt,
    this.temperature,
    this.filterPressure,
  });

  factory WaterTestValues.fromJson(Map<String, dynamic> json) =>
      WaterTestValues(
        freeChlorine: json['free_chlorine'] as num?,
        ph: json['ph'] as num?,
        totalAlkalinity: json['total_alkalinity'] as num?,
        calciumHardness: json['calcium_hardness'] as num?,
        cya: json['cya'] as num?,
        salt: json['salt'] as num?,
        temperature: json['temperature'] as num?,
        filterPressure: json['filter_pressure'] as num?,
      );

  /// Helper to convert non-null values into displayable chip strings
  List<String> toChipLabels() {
    final chips = <String>[];
    if (freeChlorine != null) chips.add('FC $freeChlorine');
    if (ph != null) chips.add('pH $ph');
    if (totalAlkalinity != null) chips.add('TA $totalAlkalinity');
    if (cya != null) chips.add('CYA $cya');
    if (salt != null) chips.add('Salt $salt');
    if (calciumHardness != null) chips.add('CH $calciumHardness');
    if (temperature != null) chips.add('Temp $temperature°');
    if (filterPressure != null) chips.add('FP $filterPressure');
    return chips;
  }
}*/