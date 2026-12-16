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

class TechnicianWorkOrderDetailResModel {
  final bool? success;
  final String? message;
  final TechnicianWorkOrderDetailData? data;

  TechnicianWorkOrderDetailResModel({
    this.success,
    this.message,
    this.data,
  });

  factory TechnicianWorkOrderDetailResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianWorkOrderDetailResModel();
    final errorMap = _asMap(map['error']);
    final resolvedMsg = (map['message'] ??
            errorMap?['message'] ??
            (map['error'] is String ? map['error'] : null))
        ?.toString();
    return TechnicianWorkOrderDetailResModel(
      success: _parseBool(map['success']),
      message: resolvedMsg,
      data: map['data'] != null
          ? TechnicianWorkOrderDetailData.fromJson(map['data'])
          : null,
    );
  }
}

class TechnicianWorkOrderDetailData {
  final String? id;
  final String number;
  final String title;
  final String? type;
  final TechnicianWorkOrderStatus? status;
  final String? dueDate;
  final String? scopeOfWork;
  final String? customerNote;
  final TechnicianWorkOrderCustomer? customer;
  final TechnicianWorkOrderPool? pool;
  final bool needsQuoteFirst;
  final List<TechnicianWorkOrderPartItem> partsUsed;
  final int? roughPriceInCents;
  final int? totalInCents;
  final List<TechnicianWorkOrderPhoto> photos;
  final List<TechnicianWorkOrderChecklistItem> checklist;
  final int photosRequired;
  final String? completedAt;
  final String? completionNote;
  final String? completedBy;
  final bool canAddPhoto;
  final bool canComplete;
  final String? invoiceId;
  final String? nextWorkOrderId;

  TechnicianWorkOrderDetailData({
    this.id,
    this.number = '',
    this.title = '',
    this.type,
    this.status,
    this.dueDate,
    this.scopeOfWork,
    this.customerNote,
    this.customer,
    this.pool,
    this.needsQuoteFirst = false,
    this.partsUsed = const [],
    this.roughPriceInCents,
    this.totalInCents,
    this.photos = const [],
    this.checklist = const [],
    this.photosRequired = 0,
    this.completedAt,
    this.completionNote,
    this.completedBy,
    this.canAddPhoto = true,
    this.canComplete = true,
    this.invoiceId,
    this.nextWorkOrderId,
  });

  TechnicianWorkOrderDetailData copyWith({
    List<TechnicianWorkOrderPhoto>? photos,
    List<TechnicianWorkOrderChecklistItem>? checklist,
    bool? canComplete,
  }) {
    return TechnicianWorkOrderDetailData(
      id: id,
      number: number,
      title: title,
      type: type,
      status: status,
      dueDate: dueDate,
      scopeOfWork: scopeOfWork,
      customerNote: customerNote,
      customer: customer,
      pool: pool,
      needsQuoteFirst: needsQuoteFirst,
      partsUsed: partsUsed,
      roughPriceInCents: roughPriceInCents,
      totalInCents: totalInCents,
      photos: photos ?? this.photos,
      checklist: checklist ?? this.checklist,
      photosRequired: photosRequired,
      completedAt: completedAt,
      completionNote: completionNote,
      completedBy: completedBy,
      canAddPhoto: canAddPhoto,
      canComplete: canComplete ?? this.canComplete,
      invoiceId: invoiceId,
      nextWorkOrderId: nextWorkOrderId,
    );
  }

  factory TechnicianWorkOrderDetailData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianWorkOrderDetailData();

    final rawParts = map['partsUsed'] ?? map['parts_used'];
    final parts = rawParts is List
        ? rawParts.map(TechnicianWorkOrderPartItem.fromJson).toList()
        : <TechnicianWorkOrderPartItem>[];

    final rawPhotos = map['photos'];
    final photos = rawPhotos is List
        ? rawPhotos
            .map(TechnicianWorkOrderPhoto.fromJson)
            .where((p) => (p.url ?? '').trim().isNotEmpty)
            .toList()
        : <TechnicianWorkOrderPhoto>[];

    final rawChecklist = map['checklist'];
    final checklist = rawChecklist is List
        ? rawChecklist.map(TechnicianWorkOrderChecklistItem.fromJson).toList()
        : <TechnicianWorkOrderChecklistItem>[];

    return TechnicianWorkOrderDetailData(
      id: map['id']?.toString(),
      number: map['number']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      type: (map['type'] ?? map['workType'] ?? map['work_type'])?.toString(),
      status: map['status'] != null
          ? TechnicianWorkOrderStatus.fromJson(map['status'])
          : null,
      dueDate: (map['dueDate'] ?? map['due_date'])?.toString(),
      scopeOfWork: (map['scopeOfWork'] ?? map['scope_of_work'])?.toString(),
      customerNote: (map['customerNote'] ?? map['customer_note'])?.toString(),
      customer: map['customer'] != null
          ? TechnicianWorkOrderCustomer.fromJson(map['customer'])
          : null,
      pool: map['pool'] != null
          ? TechnicianWorkOrderPool.fromJson(map['pool'])
          : null,
      needsQuoteFirst:
          _parseBool(map['needsQuoteFirst'] ?? map['needs_quote_first']) ??
              false,
      partsUsed: parts,
      roughPriceInCents:
          _parseInt(map['roughPriceInCents'] ?? map['rough_price_in_cents']),
      totalInCents: _parseInt(map['totalInCents'] ?? map['total_in_cents']),
      photos: photos,
      checklist: checklist,
      photosRequired:
          _parseInt(map['photosRequired'] ?? map['photos_required']) ?? 0,
      completedAt: (map['completedAt'] ?? map['completed_at'])?.toString(),
      completionNote: (map['completionNote'] ??
              map['completion_note'] ??
              map['note'])
          ?.toString(),
      completedBy: (_asMap(map['completedBy'])?['name'] ??
              map['completedByName'] ??
              map['completed_by_name'] ??
              map['technicianName'])
          ?.toString(),
      canAddPhoto:
          _parseBool(map['canAddPhoto'] ?? map['can_add_photo']) ?? true,
      canComplete:
          _parseBool(map['canComplete'] ?? map['can_complete']) ?? true,
      invoiceId: (map['invoiceId'] ?? map['invoice_id'])?.toString(),
      nextWorkOrderId:
          (map['nextWorkOrderId'] ?? map['next_work_order_id'])?.toString(),
    );
  }
}

class TechnicianWorkOrderCustomer {
  final String? id;
  final String? name;
  final String? phone;

  TechnicianWorkOrderCustomer({this.id, this.name, this.phone});

  factory TechnicianWorkOrderCustomer.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianWorkOrderCustomer();
    return TechnicianWorkOrderCustomer(
      id: map['id']?.toString(),
      name: map['name']?.toString(),
      phone: map['phone']?.toString(),
    );
  }
}

class TechnicianWorkOrderPool {
  final String? id;
  final String? name;

  TechnicianWorkOrderPool({this.id, this.name});

  factory TechnicianWorkOrderPool.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianWorkOrderPool();
    return TechnicianWorkOrderPool(
      id: map['id']?.toString(),
      name: map['name']?.toString(),
    );
  }
}

class TechnicianWorkOrderPhoto {
  final String? url;

  TechnicianWorkOrderPhoto({this.url});

  factory TechnicianWorkOrderPhoto.fromJson(dynamic json) {
    if (json is String) {
      return TechnicianWorkOrderPhoto(url: json);
    }
    final map = _asMap(json);
    if (map == null) return TechnicianWorkOrderPhoto();
    return TechnicianWorkOrderPhoto(
      url: (map['url'] ?? map['photoUrl'] ?? map['photo_url'])?.toString(),
    );
  }
}

class TechnicianWorkOrderChecklistItem {
  final String id;
  final String label;
  final bool done;

  TechnicianWorkOrderChecklistItem({
    required this.id,
    required this.label,
    required this.done,
  });

  TechnicianWorkOrderChecklistItem copyWith({bool? done}) {
    return TechnicianWorkOrderChecklistItem(
      id: id,
      label: label,
      done: done ?? this.done,
    );
  }

  factory TechnicianWorkOrderChecklistItem.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) {
      return TechnicianWorkOrderChecklistItem(id: '', label: '', done: false);
    }
    return TechnicianWorkOrderChecklistItem(
      id: (map['id'] ?? map['itemId'] ?? '').toString(),
      label: (map['label'] ?? map['title'] ?? map['name'] ?? '').toString(),
      done: _parseBool(map['done']) ?? false,
    );
  }
}

class TechnicianWorkOrderPartItem {
  final String name;
  final num? quantity;
  final String? unit;

  TechnicianWorkOrderPartItem({
    required this.name,
    this.quantity,
    this.unit,
  });

  factory TechnicianWorkOrderPartItem.fromJson(dynamic json) {
    if (json is String) {
      return TechnicianWorkOrderPartItem(name: json);
    }
    final map = _asMap(json);
    if (map == null) return TechnicianWorkOrderPartItem(name: 'Part');
    final qtyRaw = map['quantity'] ?? map['qty'];
    final qty = qtyRaw is num ? qtyRaw : num.tryParse(qtyRaw?.toString() ?? '');
    return TechnicianWorkOrderPartItem(
      name: (map['name'] ?? map['title'] ?? map['label'] ?? 'Part').toString(),
      quantity: qty,
      unit: map['unit']?.toString(),
    );
  }
}

class TechnicianWorkOrderPhotosResModel {
  final bool? success;
  final String? message;
  final String? workOrderId;
  final List<TechnicianWorkOrderPhoto> photos;

  TechnicianWorkOrderPhotosResModel({
    this.success,
    this.message,
    this.workOrderId,
    this.photos = const [],
  });

  factory TechnicianWorkOrderPhotosResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianWorkOrderPhotosResModel();
    final dataMap = _asMap(map['data']);
    final rawPhotos = dataMap?['photos'] ?? map['photos'];
    final photos = rawPhotos is List
        ? rawPhotos
            .map(TechnicianWorkOrderPhoto.fromJson)
            .where((p) => (p.url ?? '').trim().isNotEmpty)
            .toList()
        : <TechnicianWorkOrderPhoto>[];
    return TechnicianWorkOrderPhotosResModel(
      success: _parseBool(map['success']),
      message: map['message']?.toString(),
      workOrderId: (dataMap?['workOrderId'] ?? dataMap?['work_order_id'])
          ?.toString(),
      photos: photos,
    );
  }
}
