class TechnicianSyncStatusResModel {
  bool? success;
  TechnicianSyncStatusData? data;
  String? message;
  String? error;

  TechnicianSyncStatusResModel({
    this.success,
    this.data,
    this.message,
    this.error,
  });

  factory TechnicianSyncStatusResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianSyncStatusResModel();
    return TechnicianSyncStatusResModel(
      success: _toBool(map['success']),
      data: map['data'] is Map
          ? TechnicianSyncStatusData.fromJson(map['data'])
          : null,
      message: map['message']?.toString(),
      error: map['error']?.toString(),
    );
  }
}

class TechnicianSyncStatusData {
  String? deviceId;
  bool? isPrimaryForRoute;
  String? lastUploadAt;
  String? lastDownloadAt;
  String? cursor;
  int? reportedQueueCount;
  List<TechnicianSyncRecentItem> recent;

  TechnicianSyncStatusData({
    this.deviceId,
    this.isPrimaryForRoute,
    this.lastUploadAt,
    this.lastDownloadAt,
    this.cursor,
    this.reportedQueueCount,
    this.recent = const [],
  });

  int get parsedCursor => int.tryParse((cursor ?? '').trim()) ?? 0;

  factory TechnicianSyncStatusData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianSyncStatusData();
    final rawRecent = map['recent'];
    final recentItems = rawRecent is List
        ? rawRecent
            .whereType<Map>()
            .map((e) => TechnicianSyncRecentItem.fromJson(e))
            .toList()
        : <TechnicianSyncRecentItem>[];

    return TechnicianSyncStatusData(
      deviceId: (map['deviceId'] ?? map['device_id'])?.toString(),
      isPrimaryForRoute:
          _toBool(map['isPrimaryForRoute'] ?? map['is_primary_for_route']),
      lastUploadAt: (map['lastUploadAt'] ?? map['last_upload_at'])?.toString(),
      lastDownloadAt:
          (map['lastDownloadAt'] ?? map['last_download_at'])?.toString(),
      cursor: map['cursor']?.toString(),
      reportedQueueCount: _toInt(
        map['reportedQueueCount'] ?? map['reported_queue_count'],
      ),
      recent: recentItems,
    );
  }
}

class TechnicianSyncRecentItem {
  String? clientUuid;
  String? entityType;
  String? title;
  String? customerName;
  String? status;
  String? outcome;
  String? errorMessage;
  int? count;
  String? timestamp;

  TechnicianSyncRecentItem({
    this.clientUuid,
    this.entityType,
    this.title,
    this.customerName,
    this.status,
    this.outcome,
    this.errorMessage,
    this.count,
    this.timestamp,
  });

  factory TechnicianSyncRecentItem.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianSyncRecentItem();

    String? parsedErrorMessage =
        (map['errorMessage'] ?? map['error_message'])?.toString();
    if ((parsedErrorMessage == null || parsedErrorMessage.isEmpty) &&
        map['error'] is Map) {
      parsedErrorMessage = (map['error'] as Map)['message']?.toString();
    } else if ((parsedErrorMessage == null || parsedErrorMessage.isEmpty) &&
        map['error'] is String) {
      parsedErrorMessage = map['error']?.toString();
    }

    return TechnicianSyncRecentItem(
      clientUuid: (map['clientUuid'] ?? map['client_uuid'])?.toString(),
      entityType:
          (map['entityType'] ?? map['entity_type'] ?? map['type'])?.toString(),
      title: (map['title'] ?? map['label'] ?? map['summary'])?.toString(),
      customerName:
          (map['customerName'] ?? map['customer_name'] ?? map['customer'])
              ?.toString(),
      status: map['status']?.toString(),
      outcome: map['outcome']?.toString(),
      errorMessage: parsedErrorMessage,
      count: _toInt(
        map['count'] ?? map['photoCount'] ?? map['photo_count'] ?? map['qty'],
      ),
      timestamp: (map['syncedAt'] ??
              map['synced_at'] ??
              map['capturedAt'] ??
              map['captured_at'] ??
              map['createdAt'] ??
              map['created_at'])
          ?.toString(),
    );
  }
}

class TechnicianDevicesResModel {
  bool? success;
  List<TechnicianDeviceModel> devices;
  String? message;
  String? error;

  TechnicianDevicesResModel({
    this.success,
    this.devices = const [],
    this.message,
    this.error,
  });

  factory TechnicianDevicesResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianDevicesResModel();
    final dataMap = _asMap(map['data']);
    final rawDevices = dataMap?['devices'] ?? map['devices'];
    final list = rawDevices is List
        ? rawDevices
            .whereType<Map>()
            .map((e) => TechnicianDeviceModel.fromJson(e))
            .toList()
        : <TechnicianDeviceModel>[];
    return TechnicianDevicesResModel(
      success: _toBool(map['success']),
      devices: list,
      message: map['message']?.toString(),
      error: map['error']?.toString(),
    );
  }
}

class TechnicianRegisterDeviceResModel {
  bool? success;
  TechnicianDeviceModel? device;
  String? message;
  String? error;

  TechnicianRegisterDeviceResModel({
    this.success,
    this.device,
    this.message,
    this.error,
  });

  factory TechnicianRegisterDeviceResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianRegisterDeviceResModel();
    final dataMap = _asMap(map['data']);
    final rawDevice = dataMap?['device'] ?? map['device'] ?? dataMap;
    return TechnicianRegisterDeviceResModel(
      success: _toBool(map['success']),
      device: rawDevice is Map ? TechnicianDeviceModel.fromJson(rawDevice) : null,
      message: map['message']?.toString(),
      error: map['error']?.toString(),
    );
  }
}

class TechnicianDeviceModel {
  String? deviceId;
  String? platform;
  String? deviceModel;
  String? appVersion;
  bool? hasPushToken;
  bool? isPrimaryForRoute;
  String? lastSyncAt;

  TechnicianDeviceModel({
    this.deviceId,
    this.platform,
    this.deviceModel,
    this.appVersion,
    this.hasPushToken,
    this.isPrimaryForRoute,
    this.lastSyncAt,
  });

  factory TechnicianDeviceModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianDeviceModel();
    return TechnicianDeviceModel(
      deviceId: (map['deviceId'] ?? map['device_id'])?.toString(),
      platform: map['platform']?.toString(),
      deviceModel: (map['deviceModel'] ?? map['device_model'])?.toString(),
      appVersion: (map['appVersion'] ?? map['app_version'])?.toString(),
      hasPushToken: _toBool(map['hasPushToken'] ?? map['has_push_token']),
      isPrimaryForRoute:
          _toBool(map['isPrimaryForRoute'] ?? map['is_primary_for_route']),
      lastSyncAt: (map['lastSyncAt'] ?? map['last_sync_at'])?.toString(),
    );
  }
}

Map<String, dynamic>? _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

bool? _toBool(dynamic v) {
  if (v is bool) return v;
  if (v is String) {
    if (v.toLowerCase() == 'true') return true;
    if (v.toLowerCase() == 'false') return false;
  }
  return null;
}

int? _toInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}
