class VisitMediaItemModel {
  final String? id;
  final String kind; // 'photo' | 'video'
  final String subject; // 'before' | 'after' | 'filter' | 'equipment'
  final String? clientUuid;
  final String? capturedAt;
  final int? durationSeconds;
  final int? bytes;
  final bool visibleToCustomer;
  final String? url;

  const VisitMediaItemModel({
    this.id,
    this.kind = 'photo',
    this.subject = 'before',
    this.clientUuid,
    this.capturedAt,
    this.durationSeconds,
    this.bytes,
    this.visibleToCustomer = true,
    this.url,
  });

  bool get isPhoto => kind.trim().toLowerCase() == 'photo';
  bool get isVideo => kind.trim().toLowerCase() == 'video';

  factory VisitMediaItemModel.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const VisitMediaItemModel();
    return VisitMediaItemModel(
      id: map['id']?.toString(),
      kind: (map['kind'] ?? 'photo').toString().trim().toLowerCase(),
      subject: (map['subject'] ?? 'before').toString().trim(),
      clientUuid: (map['clientUuid'] ?? map['client_uuid'])?.toString(),
      capturedAt: (map['capturedAt'] ?? map['captured_at'])?.toString(),
      durationSeconds:
          _parseInt(map['durationSeconds'] ?? map['duration_seconds']),
      bytes: _parseInt(map['bytes']),
      visibleToCustomer: _parseBool(
              map['visibleToCustomer'] ?? map['visible_to_customer']) ??
          true,
      url: map['url']?.toString(),
    );
  }
}

class VisitMediaListData {
  final List<VisitMediaItemModel> items;
  final int photos;
  final int videos;

  const VisitMediaListData({
    this.items = const [],
    this.photos = 0,
    this.videos = 0,
  });

  factory VisitMediaListData.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const VisitMediaListData();
    final rawItems = map['items'];
    final items = rawItems is List
        ? rawItems.map(VisitMediaItemModel.fromJson).toList()
        : <VisitMediaItemModel>[];
    final photoItemsCount = items.where((e) => e.isPhoto).length;
    final videoItemsCount = items.where((e) => e.isVideo).length;
    return VisitMediaListData(
      items: items,
      photos: _parseInt(map['photos']) ?? photoItemsCount,
      videos: _parseInt(map['videos']) ?? videoItemsCount,
    );
  }
}

class VisitMediaListResModel {
  final bool? success;
  final String? message;
  final VisitMediaListData? data;

  const VisitMediaListResModel({
    this.success,
    this.message,
    this.data,
  });

  factory VisitMediaListResModel.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const VisitMediaListResModel();
    final errorMap = _asMap(map['error']);
    return VisitMediaListResModel(
      success: _parseBool(map['success']),
      message: (map['message'] ?? errorMap?['message'])?.toString(),
      data: map['data'] != null ? VisitMediaListData.fromJson(map['data']) : null,
    );
  }
}

class MediaUploadUrlData {
  final String? storageKey;
  final String? uploadUrl;
  final String? expiresAt;

  const MediaUploadUrlData({
    this.storageKey,
    this.uploadUrl,
    this.expiresAt,
  });

  factory MediaUploadUrlData.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const MediaUploadUrlData();
    return MediaUploadUrlData(
      storageKey: (map['storageKey'] ?? map['storage_key'])?.toString(),
      uploadUrl: (map['uploadUrl'] ?? map['upload_url'])?.toString(),
      expiresAt: (map['expiresAt'] ?? map['expires_at'])?.toString(),
    );
  }
}

class MediaUploadUrlResModel {
  final bool? success;
  final String? message;
  final MediaUploadUrlData? data;

  const MediaUploadUrlResModel({
    this.success,
    this.message,
    this.data,
  });

  factory MediaUploadUrlResModel.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const MediaUploadUrlResModel();
    final errorMap = _asMap(map['error']);
    return MediaUploadUrlResModel(
      success: _parseBool(map['success']),
      message: (map['message'] ?? errorMap?['message'])?.toString(),
      data: map['data'] != null ? MediaUploadUrlData.fromJson(map['data']) : null,
    );
  }
}

class VisitMediaConfirmResModel {
  final bool? success;
  final String? message;
  final String? errorCode;
  final VisitMediaItemModel? item;

  const VisitMediaConfirmResModel({
    this.success,
    this.message,
    this.errorCode,
    this.item,
  });

  factory VisitMediaConfirmResModel.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const VisitMediaConfirmResModel();
    final errorMap = _asMap(map['error']);
    final dataMap = _asMap(map['data']);
    return VisitMediaConfirmResModel(
      success: _parseBool(map['success']),
      message: (map['message'] ?? errorMap?['message'])?.toString(),
      errorCode: (errorMap?['code'] ?? map['code'])?.toString(),
      item: dataMap != null ? VisitMediaItemModel.fromJson(dataMap) : null,
    );
  }
}

class MultipartInitiateData {
  final String? uploadId;
  final String? storageKey;
  final int partSize;
  final String? expiresAt;

  const MultipartInitiateData({
    this.uploadId,
    this.storageKey,
    this.partSize = 2097152,
    this.expiresAt,
  });

  factory MultipartInitiateData.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const MultipartInitiateData();
    final parsedSize = _parseInt(map['partSize'] ?? map['part_size']);
    return MultipartInitiateData(
      uploadId: (map['uploadId'] ?? map['upload_id'])?.toString(),
      storageKey: (map['storageKey'] ?? map['storage_key'])?.toString(),
      partSize: (parsedSize != null && parsedSize > 0) ? parsedSize : 2097152,
      expiresAt: (map['expiresAt'] ?? map['expires_at'])?.toString(),
    );
  }
}

class MultipartInitiateResModel {
  final bool? success;
  final String? message;
  final MultipartInitiateData? data;

  const MultipartInitiateResModel({
    this.success,
    this.message,
    this.data,
  });

  factory MultipartInitiateResModel.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const MultipartInitiateResModel();
    final errorMap = _asMap(map['error']);
    return MultipartInitiateResModel(
      success: _parseBool(map['success']),
      message: (map['message'] ?? errorMap?['message'])?.toString(),
      data: map['data'] != null
          ? MultipartInitiateData.fromJson(map['data'])
          : null,
    );
  }
}

class MultipartPartUrlData {
  final String? url;
  final String? expiresAt;

  const MultipartPartUrlData({
    this.url,
    this.expiresAt,
  });

  factory MultipartPartUrlData.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const MultipartPartUrlData();
    return MultipartPartUrlData(
      url: (map['url'] ?? map['uploadUrl'])?.toString(),
      expiresAt: (map['expiresAt'] ?? map['expires_at'])?.toString(),
    );
  }
}

class MultipartPartUrlResModel {
  final bool? success;
  final String? message;
  final MultipartPartUrlData? data;

  const MultipartPartUrlResModel({
    this.success,
    this.message,
    this.data,
  });

  factory MultipartPartUrlResModel.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const MultipartPartUrlResModel();
    final errorMap = _asMap(map['error']);
    return MultipartPartUrlResModel(
      success: _parseBool(map['success']),
      message: (map['message'] ?? errorMap?['message'])?.toString(),
      data: map['data'] != null
          ? MultipartPartUrlData.fromJson(map['data'])
          : null,
    );
  }
}

class MultipartAbortResModel {
  final bool? success;
  final bool aborted;
  final String? message;

  const MultipartAbortResModel({
    this.success,
    this.aborted = false,
    this.message,
  });

  factory MultipartAbortResModel.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const MultipartAbortResModel();
    final dataMap = _asMap(map['data']);
    final errorMap = _asMap(map['error']);
    return MultipartAbortResModel(
      success: _parseBool(map['success']),
      aborted: _parseBool(dataMap?['aborted']) ?? false,
      message: (map['message'] ?? errorMap?['message'])?.toString(),
    );
  }
}

Map<String, dynamic>? _asMap(dynamic val) {
  if (val is Map<String, dynamic>) return val;
  if (val is Map) return Map<String, dynamic>.from(val);
  return null;
}

int? _parseInt(dynamic val) {
  if (val is int) return val;
  if (val is num) return val.toInt();
  if (val is String) return int.tryParse(val.trim());
  return null;
}

bool? _parseBool(dynamic val) {
  if (val is bool) return val;
  if (val is num) return val != 0;
  if (val is String) {
    final s = val.trim().toLowerCase();
    if (s == 'true' || s == '1') return true;
    if (s == 'false' || s == '0') return false;
  }
  return null;
}
