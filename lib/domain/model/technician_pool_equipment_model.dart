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
          .map((e) {
            if (e is Map) {
              return EquipmentTypeOptionModel.fromJson(
                Map<String, dynamic>.from(e),
              );
            }
            if (e is String && e.trim().isNotEmpty) {
              final s = e.trim();
              return EquipmentTypeOptionModel(key: s, label: s);
            }
            return null;
          })
          .whereType<EquipmentTypeOptionModel>()
          .where((e) => e.displayLabel.isNotEmpty)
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
    lastEvent = rawLast is Map
        ? PoolEquipmentLastEventModel.fromJson(Map<String, dynamic>.from(rawLast))
        : null;
  }
}

class CreatePoolEquipmentResModel {
  final bool? success;
  final String? message;
  final PoolEquipmentItemModel? equipment;

  const CreatePoolEquipmentResModel({
    this.success,
    this.message,
    this.equipment,
  });

  factory CreatePoolEquipmentResModel.fromJson(dynamic raw) {
    final json = raw is Map<String, dynamic>
        ? raw
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
    final dataMap = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : null;
    final errorMap = json['error'] is Map
        ? Map<String, dynamic>.from(json['error'] as Map)
        : null;
    final rawEq = dataMap?['equipment'] ?? json['equipment'];
    final resolvedMessage = (json['message'] ??
            errorMap?['message'] ??
            (json['error'] is String ? json['error'] : null))
        ?.toString();
    return CreatePoolEquipmentResModel(
      success: TechnicianPoolEquipmentResModel.toBool(json['success']),
      message: resolvedMessage,
      equipment: rawEq is Map
          ? PoolEquipmentItemModel.fromJson(Map<String, dynamic>.from(rawEq))
          : null,
    );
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

  String get displayLabel {
    final trimmedLabel = label?.trim() ?? '';
    if (trimmedLabel.isNotEmpty) return trimmedLabel;
    return key?.trim() ?? '';
  }

  EquipmentTypeOptionModel.fromJson(Map<String, dynamic> json) {
    key = json['key']?.toString();
    label = json['label']?.toString();
  }

  Map<String, dynamic> toJson() => {
        'key': key,
        'label': label,
      };
}
