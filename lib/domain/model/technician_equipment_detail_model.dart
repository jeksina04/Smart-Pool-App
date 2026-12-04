import 'technician_pool_equipment_model.dart';

class TechnicianEquipmentDetailResModel {
  bool? success;
  TechnicianEquipmentDetailData? data;
  String? message;
  String? error;

  TechnicianEquipmentDetailResModel({
    this.success,
    this.data,
    this.message,
    this.error,
  });

  TechnicianEquipmentDetailResModel.fromJson(dynamic raw) {
    final json = raw is Map<String, dynamic>
        ? raw
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
    success = TechnicianPoolEquipmentResModel.toBool(json['success']);
    data = json['data'] is Map
        ? TechnicianEquipmentDetailData.fromJson(
            Map<String, dynamic>.from(json['data'] as Map))
        : null;
    message = json['message']?.toString();
    error = json['error']?.toString();
  }
}

class TechnicianEquipmentDetailData {
  PoolEquipmentItemModel? equipment;
  String? dataPlatePhotoUrl;
  List<EquipmentHistoryEventModel>? history;

  TechnicianEquipmentDetailData({
    this.equipment,
    this.dataPlatePhotoUrl,
    this.history,
  });

  TechnicianEquipmentDetailData.fromJson(dynamic raw) {
    final json = raw is Map<String, dynamic>
        ? raw
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
    equipment = json['equipment'] is Map
        ? PoolEquipmentItemModel.fromJson(
            Map<String, dynamic>.from(json['equipment'] as Map))
        : null;
    dataPlatePhotoUrl =
        (json['dataPlatePhotoUrl'] ?? json['data_plate_photo_url'])?.toString();
    if (json['history'] is List) {
      history = (json['history'] as List)
          .whereType<Map>()
          .map((e) => EquipmentHistoryEventModel.fromJson(
              Map<String, dynamic>.from(e)))
          .toList();
    } else {
      history = [];
    }
  }
}

class EquipmentHistoryEventModel {
  String? id;
  String? type;
  String? note;
  String? reading;
  String? visitId;
  String? by;
  String? at;
  String? photoUrl;

  EquipmentHistoryEventModel({
    this.id,
    this.type,
    this.note,
    this.reading,
    this.visitId,
    this.by,
    this.at,
    this.photoUrl,
  });

  EquipmentHistoryEventModel.fromJson(dynamic raw) {
    final json = raw is Map<String, dynamic>
        ? raw
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
    id = json['id']?.toString();
    type = json['type']?.toString();
    note = json['note']?.toString();
    reading = _parseReading(json['reading']);
    visitId = (json['visitId'] ?? json['visit_id'])?.toString();
    by = json['by']?.toString();
    at = json['at']?.toString();
    photoUrl = (json['photoUrl'] ?? json['photo_url'])?.toString();
  }

  static String? _parseReading(dynamic raw) {
    if (raw == null) return null;
    if (raw is Map) {
      final value = raw['value']?.toString().trim() ?? '';
      final unit = raw['unit']?.toString().trim() ?? '';
      final combined = [value, unit].where((s) => s.isNotEmpty).join(' ');
      return combined.isNotEmpty ? combined : null;
    }
    final str = raw.toString().trim();
    return str.isNotEmpty ? str : null;
  }
}
