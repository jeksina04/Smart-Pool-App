class TechnicianWorkOrdersResModel {
  final bool? success;
  final String? message;
  final TechnicianWorkOrdersData? data;

  TechnicianWorkOrdersResModel({
    this.success,
    this.message,
    this.data,
  });

  factory TechnicianWorkOrdersResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianWorkOrdersResModel();
    return TechnicianWorkOrdersResModel(
      success: map['success'] as bool?,
      message: map['message']?.toString(),
      data: map['data'] != null
          ? TechnicianWorkOrdersData.fromJson(map['data'])
          : null,
    );
  }
}

class TechnicianWorkOrdersData {
  final String? tab;
  final List<TechnicianWorkOrderItem> workOrders;
  final List<String> workTypes;
  final bool? canCreate;

  TechnicianWorkOrdersData({
    this.tab,
    this.workOrders = const [],
    this.workTypes = const [],
    this.canCreate,
  });

  factory TechnicianWorkOrdersData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianWorkOrdersData();

    final rawOrders = map['workOrders'] ?? map['work_orders'];
    final workOrders = rawOrders is List
        ? rawOrders.map(TechnicianWorkOrderItem.fromJson).toList()
        : <TechnicianWorkOrderItem>[];

    final rawTypes = map['workTypes'] ?? map['work_types'];
    final workTypes = rawTypes is List
        ? rawTypes
            .map((e) => e?.toString().trim() ?? '')
            .where((e) => e.isNotEmpty)
            .toList()
        : <String>[];

    return TechnicianWorkOrdersData(
      tab: map['tab']?.toString(),
      workOrders: workOrders,
      workTypes: workTypes,
      canCreate: _parseBool(map['canCreate'] ?? map['can_create']),
    );
  }
}

class TechnicianWorkOrderItem {
  final String? id;
  final String number;
  final String title;
  final String? workType;
  final String? customerName;
  final TechnicianWorkOrderStatus? status;
  final String? dueDate;
  final bool needsQuoteFirst;

  TechnicianWorkOrderItem({
    this.id,
    this.number = '',
    this.title = '',
    this.workType,
    this.customerName,
    this.status,
    this.dueDate,
    this.needsQuoteFirst = false,
  });

  factory TechnicianWorkOrderItem.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianWorkOrderItem();
    return TechnicianWorkOrderItem(
      id: map['id']?.toString(),
      number: map['number']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      workType: (map['workType'] ?? map['work_type'])?.toString(),
      customerName: (map['customerName'] ?? map['customer_name'])?.toString(),
      status: map['status'] != null
          ? TechnicianWorkOrderStatus.fromJson(map['status'])
          : null,
      dueDate: (map['dueDate'] ?? map['due_date'])?.toString(),
      needsQuoteFirst:
          _parseBool(map['needsQuoteFirst'] ?? map['needs_quote_first']) ??
              false,
    );
  }
}

class TechnicianWorkOrderStatus {
  final String? key;
  final String? label;

  TechnicianWorkOrderStatus({this.key, this.label});

  factory TechnicianWorkOrderStatus.fromJson(dynamic json) {
    if (json is String) {
      return TechnicianWorkOrderStatus(key: json, label: json);
    }
    final map = _asMap(json);
    if (map == null) return TechnicianWorkOrderStatus();
    return TechnicianWorkOrderStatus(
      key: map['key']?.toString(),
      label: map['label']?.toString(),
    );
  }
}

Map<String, dynamic>? _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

bool? _parseBool(dynamic val) {
  if (val is bool) return val;
  if (val is String) {
    final lower = val.trim().toLowerCase();
    if (lower == 'true' || lower == '1') return true;
    if (lower == 'false' || lower == '0') return false;
  }
  if (val is num) return val != 0;
  return null;
}
