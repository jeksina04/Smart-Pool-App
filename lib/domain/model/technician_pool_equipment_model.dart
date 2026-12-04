import 'technician_visit_detail_model.dart';

class TechnicianPoolEquipmentResModel {
  bool? success;
  TechnicianPoolEquipmentData? data;
  String? message;
  String? error;

  TechnicianPoolEquipmentResModel({
    this.success,
    this.data,
    this.message,
    this.error,
  });

  TechnicianPoolEquipmentResModel.fromJson(dynamic raw) {
    final json = raw is Map<String, dynamic>
        ? raw
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
    success = toBool(json['success']);
    data = json['data'] is Map
        ? TechnicianPoolEquipmentData.fromJson(
            Map<String, dynamic>.from(json['data'] as Map))
        : null;
    message = json['message']?.toString();
    error = json['error']?.toString();
  }

  static bool? toBool(dynamic v) {
    if (v is bool) return v;
    if (v is String) {
      if (v.toLowerCase() == 'true') return true;
      if (v.toLowerCase() == 'false') return false;
    }
    return null;
  }
}

class TechnicianPoolEquipmentData {
  VisitPoolModel? pool;
  List<PoolEquipmentItemModel>? equipment;
  List<EquipmentTypeOptionModel>? equipmentTypes;

  TechnicianPoolEquipmentData({
    this.pool,
    this.equipment,
    this.equipmentTypes,
  });

  TechnicianPoolEquipmentData.fromJson(dynamic raw) {
    final json = raw is Map<String, dynamic>
        ? raw
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
    pool = json['pool'] is Map
        ? VisitPoolModel.fromJson(
            Map<String, dynamic>.from(json['pool'] as Map))
        : null;

    if (json['equipment'] is List) {
      equipment = (json['equipment'] as List)
          .whereType<Map>()
          .map((e) => PoolEquipmentItemModel.fromJson(
              Map<String, dynamic>.from(e)))
          .toList();
    } else {
      equipment = [];
    }

    final rawTypes = json['equipmentTypes'] ?? json['equipment_types'];
    if (rawTypes is List) {
      equipmentTypes = rawTypes
          .whereType<Map>()
          .map((e) => EquipmentTypeOptionModel.fromJson(
              Map<String, dynamic>.from(e)))
          .toList();
    } else {
      equipmentTypes = [];
    }
  }
}

class PoolEquipmentItemModel {
  String? id;
  String? poolId;
  String? type;
  String? brand;
  String? model;
  String? serialNumber;
  String? installedDate;
  String? warrantyExpiryDate;
  String? warrantyStatus;
  String? condition;
  String? notes;
  PoolEquipmentLastEventModel? lastEvent;

  PoolEquipmentItemModel({
    this.id,
    this.poolId,
    this.type,
    this.brand,
    this.model,
    this.serialNumber,
    this.installedDate,
    this.warrantyExpiryDate,
    this.warrantyStatus,
    this.condition,
    this.notes,
    this.lastEvent,
  });

  PoolEquipmentItemModel.fromJson(Map<String, dynamic> json) {
    id = json['id']?.toString();
    poolId = (json['poolId'] ?? json['pool_id'])?.toString();
    type = json['type']?.toString();
    brand = json['brand']?.toString();
    model = json['model']?.toString();
    serialNumber =
        (json['serialNumber'] ?? json['serial_number'])?.toString();
    installedDate =
        (json['installedDate'] ?? json['installed_date'])?.toString();
    warrantyExpiryDate =
        (json['warrantyExpiryDate'] ?? json['warranty_expiry_date'])
            ?.toString();
    warrantyStatus =
        (json['warrantyStatus'] ?? json['warranty_status'])?.toString();
    condition = json['condition']?.toString();
    notes = json['notes']?.toString();
    final rawLast = json['lastEvent'] ?? json['last_event'];
    lastEvent = rawLast is Map<String, dynamic>
        ? PoolEquipmentLastEventModel.fromJson(rawLast)
        : null;
  }
}

class PoolEquipmentLastEventModel {
  String? type;
  String? at;

  PoolEquipmentLastEventModel({this.type, this.at});

  PoolEquipmentLastEventModel.fromJson(Map<String, dynamic> json) {
    type = json['type']?.toString();
    at = json['at']?.toString();
  }
}

class EquipmentTypeOptionModel {
  String? key;
  String? label;

  EquipmentTypeOptionModel({this.key, this.label});

  EquipmentTypeOptionModel.fromJson(Map<String, dynamic> json) {
    key = json['key']?.toString();
    label = json['label']?.toString();
  }
}
