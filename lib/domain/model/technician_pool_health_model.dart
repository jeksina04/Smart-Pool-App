import 'technician_pool_equipment_model.dart';

int? _parseNullableInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.round();
  final n = num.tryParse(v.toString().trim());
  return n?.round();
}

num? _parseNullableNum(dynamic v) {
  if (v == null) return null;
  if (v is num) return v;
  return num.tryParse(v.toString().trim());
}

class TechnicianPoolHealthResModel {
  bool? success;
  TechnicianPoolHealthData? data;
  String? message;
  String? error;

  TechnicianPoolHealthResModel({
    this.success,
    this.data,
    this.message,
    this.error,
  });

  TechnicianPoolHealthResModel.fromJson(dynamic raw) {
    final json = raw is Map<String, dynamic>
        ? raw
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
    success = TechnicianPoolEquipmentResModel.toBool(json['success']);
    data = json['data'] is Map
        ? TechnicianPoolHealthData.fromJson(
            Map<String, dynamic>.from(json['data'] as Map))
        : null;
    message = json['message']?.toString();
    error = json['error']?.toString();
  }
}

class TechnicianPoolHealthData {
  String? poolId;
  int? score;
  String? status;
  String? measuredAt;
  PoolHealthComponentsModel? components;
  String? risk;
  List<PoolHealthReadingModel>? readings;
  List<PoolHealthEquipmentWatchModel>? equipmentWatch;
  List<String>? why;
  bool? readOnly;

  TechnicianPoolHealthData({
    this.poolId,
    this.score,
    this.status,
    this.measuredAt,
    this.components,
    this.risk,
    this.readings,
    this.equipmentWatch,
    this.why,
    this.readOnly,
  });

  TechnicianPoolHealthData.fromJson(dynamic raw) {
    final json = raw is Map<String, dynamic>
        ? raw
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
    poolId = (json['poolId'] ?? json['pool_id'])?.toString();
    score = _parseNullableInt(json['score']);
    status = json['status']?.toString();
    measuredAt = (json['measuredAt'] ?? json['measured_at'])?.toString();
    components = json['components'] is Map
        ? PoolHealthComponentsModel.fromJson(
            Map<String, dynamic>.from(json['components'] as Map))
        : null;
    risk = json['risk']?.toString();
    if (json['readings'] is List) {
      readings = (json['readings'] as List)
          .whereType<Map>()
          .map((e) =>
              PoolHealthReadingModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      readings = [];
    }
    final rawWatch = json['equipmentWatch'] ?? json['equipment_watch'];
    if (rawWatch is List) {
      equipmentWatch = rawWatch
          .whereType<Map>()
          .map((e) => PoolHealthEquipmentWatchModel.fromJson(
              Map<String, dynamic>.from(e)))
          .toList();
    } else {
      equipmentWatch = [];
    }
    if (json['why'] is List) {
      why = (json['why'] as List)
          .where((e) => e != null)
          .map((e) => e.toString())
          .toList();
    } else {
      why = [];
    }
    readOnly =
        TechnicianPoolEquipmentResModel.toBool(json['readOnly'] ?? json['read_only']);
  }
}

class PoolHealthComponentsModel {
  int? chemistry;
  int? equipment;
  int? cleanliness;

  PoolHealthComponentsModel({
    this.chemistry,
    this.equipment,
    this.cleanliness,
  });

  PoolHealthComponentsModel.fromJson(dynamic raw) {
    final json = raw is Map<String, dynamic>
        ? raw
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
    chemistry = _parseNullableInt(json['chemistry']);
    equipment = _parseNullableInt(json['equipment']);
    cleanliness = _parseNullableInt(json['cleanliness']);
  }
}

class PoolHealthReadingModel {
  String? parameter;
  String? label;
  num? value;
  String? unit;
  bool? isOutOfRange;

  PoolHealthReadingModel({
    this.parameter,
    this.label,
    this.value,
    this.unit,
    this.isOutOfRange,
  });

  PoolHealthReadingModel.fromJson(dynamic raw) {
    final json = raw is Map<String, dynamic>
        ? raw
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
    parameter = json['parameter']?.toString();
    label = json['label']?.toString();
    value = _parseNullableNum(json['value']);
    unit = json['unit']?.toString();
    isOutOfRange = TechnicianPoolEquipmentResModel.toBool(
        json['isOutOfRange'] ?? json['is_out_of_range']);
  }
}

class PoolHealthEquipmentWatchModel {
  String? id;
  String? type;
  String? brand;
  String? warrantyExpiryDate;

  PoolHealthEquipmentWatchModel({
    this.id,
    this.type,
    this.brand,
    this.warrantyExpiryDate,
  });

  PoolHealthEquipmentWatchModel.fromJson(dynamic raw) {
    final json = raw is Map<String, dynamic>
        ? raw
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
    id = json['id']?.toString();
    type = json['type']?.toString();
    brand = json['brand']?.toString();
    warrantyExpiryDate =
        (json['warrantyExpiryDate'] ?? json['warranty_expiry_date'])?.toString();
  }
}
