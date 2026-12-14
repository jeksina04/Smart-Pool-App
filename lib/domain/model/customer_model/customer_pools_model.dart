// Run this command to regenerate generated Dart files after modifying
// models, JSON serialization, Freezed, Injectable, Retrofit, or other
// code-generation annotations.
//
// Command:
// flutter pub run build_runner build --delete-conflicting-outputs

import 'package:json_annotation/json_annotation.dart';

part 'customer_pools_model.g.dart';

@JsonSerializable(explicitToJson: true)
class CustomerPoolsResModel {
  final bool? success;
  final String? message;
  final CustomerPoolsData? data;

  CustomerPoolsResModel({this.success, this.message, this.data});

  factory CustomerPoolsResModel.fromJson(Map<String, dynamic> json) => _$CustomerPoolsResModelFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerPoolsResModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CustomerPoolsData {
  final List<PoolDetailModel>? pools;
  final List<EquipmentItemModel>? equipment;

  CustomerPoolsData({this.pools, this.equipment});

  factory CustomerPoolsData.fromJson(Map<String, dynamic> json) => _$CustomerPoolsDataFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerPoolsDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class PoolDetailModel {
  final String? id;
  final String? name;
  final num? volumeGallons;
  final String? sanitizerType;
  final String? surfaceType;
  final String? installType;

  PoolDetailModel({
    this.id,
    this.name,
    this.volumeGallons,
    this.sanitizerType,
    this.surfaceType,
    this.installType,
  });

  factory PoolDetailModel.fromJson(Map<String, dynamic> json) => _$PoolDetailModelFromJson(json);
  Map<String, dynamic> toJson() => _$PoolDetailModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class EquipmentItemModel {
  final String? id;
  final String? poolId;
  final String? type;
  final String? brand;
  final String? modelName;
  final String? serialNumber;
  final String? installedDate;
  final String? warrantyExpiryDate;
  final String? condition; // "ok", "watch"

  EquipmentItemModel({
    this.id,
    this.poolId,
    this.type,
    this.brand,
    this.modelName,
    this.serialNumber,
    this.installedDate,
    this.warrantyExpiryDate,
    this.condition,
  });

  factory EquipmentItemModel.fromJson(Map<String, dynamic> json) => _$EquipmentItemModelFromJson(json);
  Map<String, dynamic> toJson() => _$EquipmentItemModelToJson(this);

  bool get isOk => condition?.toLowerCase() == 'ok';
}

/*class CustomerPoolsResModel {
  final bool? success;
  final String? message;
  final CustomerPoolsData? data;

  CustomerPoolsResModel({this.success, this.message, this.data});

  factory CustomerPoolsResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return CustomerPoolsResModel();
    return CustomerPoolsResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] is Map<String, dynamic>
          ? CustomerPoolsData.fromJson(json['data'])
          : null,
    );
  }
}

class CustomerPoolsData {
  final List<PoolDetailModel>? pools;
  final List<EquipmentItemModel>? equipment;

  CustomerPoolsData({this.pools, this.equipment});

  factory CustomerPoolsData.fromJson(Map<String, dynamic> json) => CustomerPoolsData(
    pools: json['pools'] is List
        ? (json['pools'] as List).map((i) => PoolDetailModel.fromJson(i)).toList()
        : [],
    equipment: json['equipment'] is List
        ? (json['equipment'] as List)
        .map((i) => EquipmentItemModel.fromJson(i))
        .toList()
        : [],
  );
}

class PoolDetailModel {
  final String? id;
  final String? name;
  final num? volumeGallons;
  final String? sanitizerType;
  final String? surfaceType;
  final String? installType;

  PoolDetailModel({
    this.id,
    this.name,
    this.volumeGallons,
    this.sanitizerType,
    this.surfaceType,
    this.installType,
  });

  factory PoolDetailModel.fromJson(Map<String, dynamic> json) => PoolDetailModel(
    id: json['id']?.toString(),
    name: json['name'] as String?,
    volumeGallons: json['volumeGallons'] as num?,
    sanitizerType: json['sanitizerType'] as String?,
    surfaceType: json['surfaceType'] as String?,
    installType: json['installType'] as String?,
  );
}

class EquipmentItemModel {
  final String? id;
  final String? poolId;
  final String? type;
  final String? brand;
  final String? modelName;
  final String? serialNumber;
  final String? installedDate;
  final String? warrantyExpiryDate;
  final String? condition; // "ok", "watch"

  EquipmentItemModel({
    this.id,
    this.poolId,
    this.type,
    this.brand,
    this.modelName,
    this.serialNumber,
    this.installedDate,
    this.warrantyExpiryDate,
    this.condition,
  });

  factory EquipmentItemModel.fromJson(Map<String, dynamic> json) => EquipmentItemModel(
    id: json['id']?.toString(),
    poolId: json['poolId']?.toString(),
    type: json['type'] as String?,
    brand: json['brand'] as String?,
    modelName: json['modelName'] as String?,
    serialNumber: json['serialNumber'] as String?,
    installedDate: json['installedDate'] as String?,
    warrantyExpiryDate: json['warrantyExpiryDate'] as String?,
    condition: json['condition'] as String?,
  );

  bool get isOk => condition?.toLowerCase() == 'ok';
}*/