class TechnicianNotificationsResModel {
  final bool? success;
  final String? message;
  final TechnicianNotificationsData? data;

  TechnicianNotificationsResModel({
    this.success,
    this.message,
    this.data,
  });

  factory TechnicianNotificationsResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianNotificationsResModel();
    return TechnicianNotificationsResModel(
      success: map['success'] as bool?,
      message: map['message']?.toString(),
      data: map['data'] != null
          ? TechnicianNotificationsData.fromJson(map['data'])
          : null,
    );
  }
}

class TechnicianNotificationsData {
  final int? unreadCount;
  final String? readThrough;
  final List<TechnicianNotificationItem> items;

  TechnicianNotificationsData({
    this.unreadCount,
    this.readThrough,
    this.items = const [],
  });

  factory TechnicianNotificationsData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianNotificationsData();
    final rawItems = map['items'];
    final items = rawItems is List
        ? rawItems.map(TechnicianNotificationItem.fromJson).toList()
        : <TechnicianNotificationItem>[];
    return TechnicianNotificationsData(
      unreadCount: _parseInt(map['unreadCount'] ?? map['unread_count']),
      readThrough: (map['readThrough'] ?? map['read_through'])?.toString(),
      items: items,
    );
  }
}

class TechnicianNotificationItem {
  final String? id;
  final String type;
  final String title;
  final String body;
  final String? createdAt;
  final TechnicianNotificationTarget? target;
  final bool read;

  TechnicianNotificationItem({
    this.id,
    this.type = '',
    this.title = '',
    this.body = '',
    this.createdAt,
    this.target,
    this.read = false,
  });

  factory TechnicianNotificationItem.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianNotificationItem();
    return TechnicianNotificationItem(
      id: map['id']?.toString(),
      type: map['type']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      body: map['body']?.toString() ?? '',
      createdAt: (map['createdAt'] ?? map['created_at'])?.toString(),
      target: map['target'] != null
          ? TechnicianNotificationTarget.fromJson(map['target'])
          : null,
      read: (map['read'] as bool?) ?? false,
    );
  }

  TechnicianNotificationItem copyWith({bool? read}) {
    return TechnicianNotificationItem(
      id: id,
      type: type,
      title: title,
      body: body,
      createdAt: createdAt,
      target: target,
      read: read ?? this.read,
    );
  }
}

class TechnicianNotificationTarget {
  final String? screen;
  final String? id;

  TechnicianNotificationTarget({
    this.screen,
    this.id,
  });

  factory TechnicianNotificationTarget.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianNotificationTarget();
    return TechnicianNotificationTarget(
      screen: map['screen']?.toString(),
      id: map['id']?.toString(),
    );
  }
}

class TechnicianNotificationsReadResModel {
  final bool? success;
  final String? message;
  final TechnicianNotificationsReadData? data;

  TechnicianNotificationsReadResModel({
    this.success,
    this.message,
    this.data,
  });

  factory TechnicianNotificationsReadResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianNotificationsReadResModel();
    return TechnicianNotificationsReadResModel(
      success: map['success'] as bool?,
      message: map['message']?.toString(),
      data: map['data'] != null
          ? TechnicianNotificationsReadData.fromJson(map['data'])
          : null,
    );
  }
}

class TechnicianNotificationsReadData {
  final String? readThrough;

  TechnicianNotificationsReadData({this.readThrough});

  factory TechnicianNotificationsReadData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianNotificationsReadData();
    return TechnicianNotificationsReadData(
      readThrough: (map['readThrough'] ?? map['read_through'])?.toString(),
    );
  }
}

Map<String, dynamic>? _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

int? _parseInt(dynamic val) {
  if (val is int) return val;
  if (val is num) return val.toInt();
  if (val is String) return int.tryParse(val.trim());
  return null;
}
