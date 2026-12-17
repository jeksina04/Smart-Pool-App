// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_pools_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerPoolsResModel _$CustomerPoolsResModelFromJson(
        Map<String, dynamic> json) =>
    CustomerPoolsResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : CustomerPoolsData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CustomerPoolsResModelToJson(
        CustomerPoolsResModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data?.toJson(),
    };

CustomerPoolsData _$CustomerPoolsDataFromJson(Map<String, dynamic> json) =>
    CustomerPoolsData(
      pools: (json['pools'] as List<dynamic>?)
          ?.map((e) => PoolDetailModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      equipment: (json['equipment'] as List<dynamic>?)
          ?.map((e) => EquipmentItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CustomerPoolsDataToJson(CustomerPoolsData instance) =>
    <String, dynamic>{
      'pools': instance.pools?.map((e) => e.toJson()).toList(),
      'equipment': instance.equipment?.map((e) => e.toJson()).toList(),
    };

PoolDetailModel _$PoolDetailModelFromJson(Map<String, dynamic> json) =>
    PoolDetailModel(
      id: json['id'] as String?,
      name: json['name'] as String?,
      volumeGallons: json['volumeGallons'] as num?,
      sanitizerType: json['sanitizerType'] as String?,
      surfaceType: json['surfaceType'] as String?,
      installType: json['installType'] as String?,
    );

Map<String, dynamic> _$PoolDetailModelToJson(PoolDetailModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'volumeGallons': instance.volumeGallons,
      'sanitizerType': instance.sanitizerType,
      'surfaceType': instance.surfaceType,
      'installType': instance.installType,
    };

EquipmentItemModel _$EquipmentItemModelFromJson(Map<String, dynamic> json) =>
    EquipmentItemModel(
      id: json['id'] as String?,
      poolId: json['poolId'] as String?,
      type: json['type'] as String?,
      brand: json['brand'] as String?,
      modelName: json['modelName'] as String?,
      serialNumber: json['serialNumber'] as String?,
      installedDate: json['installedDate'] as String?,
      warrantyExpiryDate: json['warrantyExpiryDate'] as String?,
      condition: json['condition'] as String?,
    );

Map<String, dynamic> _$EquipmentItemModelToJson(EquipmentItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'poolId': instance.poolId,
      'type': instance.type,
      'brand': instance.brand,
      'modelName': instance.modelName,
      'serialNumber': instance.serialNumber,
      'installedDate': instance.installedDate,
      'warrantyExpiryDate': instance.warrantyExpiryDate,
      'condition': instance.condition,
    };
