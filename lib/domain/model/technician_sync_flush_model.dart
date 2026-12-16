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
  List<TechnicianSyncFlushResultItem> parsedResults = [];
  String? serverTimestamp;

  TechnicianSyncFlushData({
    this.cursor,
    this.processedCount,
    this.results,
    this.parsedResults = const [],
    this.serverTimestamp,
  });

  int get parsedCursor => int.tryParse((cursor ?? '').trim()) ?? 0;

  TechnicianSyncFlushData.fromJson(Map<String, dynamic> json) {
    cursor = json['cursor']?.toString();
    processedCount = TechnicianSyncFlushResModel._toInt(
      json['processedCount'] ?? json['processed_count'],
    );
    results = json['results'] is List ? (json['results'] as List) : [];
    parsedResults = (results ?? const [])
        .whereType<Map>()
        .map((e) => TechnicianSyncFlushResultItem.fromJson(
              Map<String, dynamic>.from(e),
            ))
        .toList();
    serverTimestamp =
        (json['serverTimestamp'] ?? json['server_timestamp'])?.toString();
  }
}

class TechnicianSyncFlushResultItem {
  String? clientUuid;
  String? status;
  String? outcome;
  String? errorCode;
  String? errorMessage;

  TechnicianSyncFlushResultItem({
    this.clientUuid,
    this.status,
    this.outcome,
    this.errorCode,
    this.errorMessage,
  });

  bool get isSynced => status?.toLowerCase() == 'synced';
  bool get isRejected => status?.toLowerCase() == 'rejected';

  factory TechnicianSyncFlushResultItem.fromJson(Map<String, dynamic> json) {
    String? errCode;
    String? errMsg;
    final err = json['error'];
    if (err is Map) {
      errCode = err['code']?.toString();
      errMsg = err['message']?.toString();
    } else if (err is String) {
      errMsg = err;
    }
    errMsg ??= (json['errorMessage'] ?? json['error_message'] ?? json['message'])
        ?.toString();

    return TechnicianSyncFlushResultItem(
      clientUuid: (json['clientUuid'] ?? json['client_uuid'])?.toString(),
      status: json['status']?.toString(),
      outcome: json['outcome']?.toString(),
      errorCode: errCode,
      errorMessage: errMsg,
    );
  }
}
