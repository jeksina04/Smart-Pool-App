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
  final String? scopeOfWork;
  final int? roughPriceInCents;
  final TechnicianWorkOrderStatus? status;
  final String? dueDate;
  final bool needsQuoteFirst;

  TechnicianWorkOrderItem({
    this.id,
    this.number = '',
    this.title = '',
    this.workType,
    this.customerName,
    this.scopeOfWork,
    this.roughPriceInCents,
    this.status,
    this.dueDate,
    this.needsQuoteFirst = false,
  });

  factory TechnicianWorkOrderItem.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianWorkOrderItem();
    final customerMap = _asMap(map['customer']);
    return TechnicianWorkOrderItem(
      id: map['id']?.toString(),
      number: map['number']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      workType:
          (map['workType'] ?? map['work_type'] ?? map['type'])?.toString(),
      customerName: (map['customerName'] ??
              map['customer_name'] ??
              customerMap?['name'])
          ?.toString(),
      scopeOfWork: (map['scopeOfWork'] ?? map['scope_of_work'])?.toString(),
      roughPriceInCents:
          _parseInt(map['roughPriceInCents'] ?? map['rough_price_in_cents']),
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

class CreateTechnicianWorkOrderResModel {
  final bool? success;
  final String? message;
  final TechnicianWorkOrderItem? workOrder;

  CreateTechnicianWorkOrderResModel({
    this.success,
    this.message,
    this.workOrder,
  });

  factory CreateTechnicianWorkOrderResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return CreateTechnicianWorkOrderResModel();
    final dataMap = _asMap(map['data']);
    final errorMap = _asMap(map['error']);
    final resolvedMessage = (map['message'] ??
            errorMap?['message'] ??
            (map['error'] is String ? map['error'] : null))
        ?.toString();
    final rawOrder = dataMap?['workOrder'] ??
        dataMap?['work_order'] ??
        map['workOrder'] ??
        map['work_order'];
    return CreateTechnicianWorkOrderResModel(
      success: _parseBool(map['success']),
      message: resolvedMessage,
      workOrder:
          rawOrder != null ? TechnicianWorkOrderItem.fromJson(rawOrder) : null,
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

int? _parseInt(dynamic val) {
  if (val is int) return val;
  if (val is num) return val.toInt();
  if (val is String) return int.tryParse(val.trim());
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
