import 'technician_pool_equipment_model.dart';

class TechnicianVisitStartResModel {
  bool? success;
  TechnicianVisitStartData? data;
  String? etag;
  String? message;
  String? error;

  TechnicianVisitStartResModel({
    this.success,
    this.data,
    this.etag,
    this.message,
    this.error,
  });

  TechnicianVisitStartResModel.fromJson(
    dynamic raw, {
    String? headerEtag,
  }) {
    final json = raw is Map<String, dynamic>
        ? raw
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
    success = TechnicianPoolEquipmentResModel.toBool(json['success']);
    data = json['data'] is Map
        ? TechnicianVisitStartData.fromJson(
            Map<String, dynamic>.from(json['data'] as Map))
        : null;
    etag = (headerEtag != null && headerEtag.trim().isNotEmpty)
        ? headerEtag.trim()
        : data?.etag;
    if (data != null && (data!.etag == null || data!.etag!.isEmpty)) {
      data!.etag = etag;
    }
    message = json['message']?.toString();
    error = json['error']?.toString();
  }
}

class TechnicianVisitStartData {
  String? visitId;
  String? status;
  String? arrivedAt;
  String? etag;

  TechnicianVisitStartData({
    this.visitId,
    this.status,
    this.arrivedAt,
    this.etag,
  });

  TechnicianVisitStartData.fromJson(dynamic raw) {
    final json = raw is Map<String, dynamic>
        ? raw
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
    visitId = (json['visitId'] ?? json['visit_id'])?.toString();
    status = json['status']?.toString();
    arrivedAt = (json['arrivedAt'] ?? json['arrived_at'])?.toString();
    etag = json['etag']?.toString();
  }
}
