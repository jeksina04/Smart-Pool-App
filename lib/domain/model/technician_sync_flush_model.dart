class TechnicianSyncFlushResModel {
  bool? success;
  TechnicianSyncFlushData? data;
  String? message;
  String? error;

  TechnicianSyncFlushResModel({
    this.success,
    this.data,
    this.message,
    this.error,
  });

  TechnicianSyncFlushResModel.fromJson(Map<String, dynamic> json) {
    success = _toBool(json['success']);
    data = json['data'] is Map<String, dynamic>
        ? TechnicianSyncFlushData.fromJson(
            json['data'] as Map<String, dynamic>)
        : null;
    message = json['message']?.toString();
    error = json['error']?.toString();
  }

  static bool? _toBool(dynamic v) {
    if (v is bool) return v;
    if (v is String) {
      if (v.toLowerCase() == 'true') return true;
      if (v.toLowerCase() == 'false') return false;
    }
    return null;
  }

  static int? _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}

class TechnicianSyncFlushData {
  String? cursor;
  int? processedCount;
  List<dynamic>? results;
  String? serverTimestamp;

  TechnicianSyncFlushData({
    this.cursor,
    this.processedCount,
    this.results,
    this.serverTimestamp,
  });

  TechnicianSyncFlushData.fromJson(Map<String, dynamic> json) {
    cursor = json['cursor']?.toString();
    processedCount = TechnicianSyncFlushResModel._toInt(
      json['processedCount'] ?? json['processed_count'],
    );
    results = json['results'] is List ? (json['results'] as List) : [];
    serverTimestamp =
        (json['serverTimestamp'] ?? json['server_timestamp'])?.toString();
  }
}
