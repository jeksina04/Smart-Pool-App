class TechnicianVisitDetailResModel {
  bool? success;
  TechnicianVisitDetailData? data;
  String? etag;
  String? message;
  String? error;

  TechnicianVisitDetailResModel({
    this.success,
    this.data,
    this.etag,
    this.message,
    this.error,
  });

  TechnicianVisitDetailResModel.fromJson(
    Map<String, dynamic> json, {
    String? headerEtag,
  }) {
    success = _toBool(json['success']);
    data = json['data'] is Map<String, dynamic>
        ? TechnicianVisitDetailData.fromJson(
            json['data'] as Map<String, dynamic>)
        : null;
    etag = (headerEtag != null && headerEtag.isNotEmpty)
        ? headerEtag
        : data?.etag;
    if (data != null && (data!.etag == null || data!.etag!.isEmpty)) {
      data!.etag = etag;
    }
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

  static num? _toNum(dynamic v) {
    if (v is num) return v;
    if (v is String) return num.tryParse(v);
    return null;
  }

  static double? _toDouble(dynamic v) {
    if (v is double) return v;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }
}

class TechnicianVisitDetailData {
  String? id;
  String? status;
  String? scheduledDate;
  String? arrivedAt;
  String? completedAt;
  VisitStopInfoModel? stop;
  VisitCustomerModel? customer;
  VisitAddressModel? address;
  VisitAccessModel? access;
  VisitPoolModel? pool;
  String? poolId;
  int? healthScore;
  VisitCountsModel? counts;
  VisitChecklistModel? checklist;
  List<VisitReadingModel>? readings;
  List<dynamic>? media;
  String? customerNotes;
  String? officeNotes;
  VisitSignatureModel? signature;
  VisitChargesModel? charges;
  String? etag;

  TechnicianVisitDetailData({
    this.id,
    this.status,
    this.scheduledDate,
    this.arrivedAt,
    this.completedAt,
    this.stop,
    this.customer,
    this.address,
    this.access,
    this.pool,
    this.poolId,
    this.healthScore,
    this.counts,
    this.checklist,
    this.readings,
    this.media,
    this.customerNotes,
    this.officeNotes,
    this.signature,
    this.charges,
    this.etag,
  });

  TechnicianVisitDetailData.fromJson(Map<String, dynamic> json) {
    id = json['id']?.toString();
    status = json['status']?.toString();
    scheduledDate =
        (json['scheduledDate'] ?? json['scheduled_date'])?.toString();
    arrivedAt = (json['arrivedAt'] ?? json['arrived_at'])?.toString();
    completedAt = (json['completedAt'] ?? json['completed_at'])?.toString();

    stop = json['stop'] is Map
        ? VisitStopInfoModel.fromJson(
            Map<String, dynamic>.from(json['stop'] as Map))
        : null;
    customer = json['customer'] is Map
        ? VisitCustomerModel.fromJson(
            Map<String, dynamic>.from(json['customer'] as Map))
        : null;
    address = json['address'] is Map
        ? VisitAddressModel.fromJson(
            Map<String, dynamic>.from(json['address'] as Map))
        : null;
    access = json['access'] is Map
        ? VisitAccessModel.fromJson(
            Map<String, dynamic>.from(json['access'] as Map))
        : null;
    pool = json['pool'] is Map
        ? VisitPoolModel.fromJson(
            Map<String, dynamic>.from(json['pool'] as Map))
        : null;
    poolId = (json['poolId'] ?? json['pool_id'] ?? pool?.id)?.toString();
    healthScore = TechnicianVisitDetailResModel._toInt(
      json['healthScore'] ?? json['health_score'],
    );
    counts = json['counts'] is Map<String, dynamic>
        ? VisitCountsModel.fromJson(json['counts'] as Map<String, dynamic>)
        : null;
    checklist = json['checklist'] is Map<String, dynamic>
        ? VisitChecklistModel.fromJson(
            json['checklist'] as Map<String, dynamic>)
        : null;
    if (json['readings'] is List) {
      readings = (json['readings'] as List)
          .whereType<Map<String, dynamic>>()
          .map(VisitReadingModel.fromJson)
          .toList();
    } else {
      readings = [];
    }
    media = json['media'] is List ? (json['media'] as List) : [];
    customerNotes =
        (json['customerNotes'] ?? json['customer_notes'])?.toString();
    officeNotes = (json['officeNotes'] ?? json['office_notes'])?.toString();
    signature = json['signature'] is Map<String, dynamic>
        ? VisitSignatureModel.fromJson(
            json['signature'] as Map<String, dynamic>)
        : null;
    charges = json['charges'] is Map<String, dynamic>
        ? VisitChargesModel.fromJson(json['charges'] as Map<String, dynamic>)
        : null;
    etag = json['etag']?.toString();
  }
}

class VisitStopInfoModel {
  String? id;
  String? routeId;
  int? sequence;
  String? status;
  String? eta;
  int? durationMinutes;

  VisitStopInfoModel({
    this.id,
    this.routeId,
    this.sequence,
    this.status,
    this.eta,
    this.durationMinutes,
  });

  VisitStopInfoModel.fromJson(Map<String, dynamic> json) {
    id = json['id']?.toString();
    routeId = (json['routeId'] ?? json['route_id'])?.toString();
    sequence = TechnicianVisitDetailResModel._toInt(json['sequence']);
    status = json['status']?.toString();
    eta = json['eta']?.toString();
    durationMinutes = TechnicianVisitDetailResModel._toInt(
      json['durationMinutes'] ?? json['duration_minutes'],
    );
  }
}

class VisitCustomerModel {
  String? id;
  String? name;
  String? phone;

  VisitCustomerModel({this.id, this.name, this.phone});

  VisitCustomerModel.fromJson(Map<String, dynamic> json) {
    id = json['id']?.toString();
    name = json['name']?.toString();
    phone = json['phone']?.toString();
  }
}

class VisitAddressModel {
  String? line1;
  String? line2;
  String? city;
  String? state;
  String? zip;
  double? lat;
  double? lng;

  VisitAddressModel({
    this.line1,
    this.line2,
    this.city,
    this.state,
    this.zip,
    this.lat,
    this.lng,
  });

  VisitAddressModel.fromJson(Map<String, dynamic> json) {
    line1 = json['line1']?.toString();
    line2 = json['line2']?.toString();
    city = json['city']?.toString();
    state = json['state']?.toString();
    zip = json['zip']?.toString();
    lat = TechnicianVisitDetailResModel._toDouble(json['lat']);
    lng = TechnicianVisitDetailResModel._toDouble(json['lng']);
  }

  String get cityStateZip {
    final cityStr = city?.trim() ?? '';
    final stateZip = [state?.trim() ?? '', zip?.trim() ?? '']
        .where((s) => s.isNotEmpty)
        .join(' ');
    return [cityStr, stateZip].where((s) => s.isNotEmpty).join(', ');
  }

  String get fullAddress {
    return [line1 ?? '', line2 ?? '', cityStateZip]
        .where((s) => s.trim().isNotEmpty)
        .join(', ');
  }
}

class VisitAccessModel {
  String? gateCode;
  bool? dogsOnSite;
  String? accessNotes;

  VisitAccessModel({this.gateCode, this.dogsOnSite, this.accessNotes});

  VisitAccessModel.fromJson(Map<String, dynamic> json) {
    gateCode = (json['gateCode'] ?? json['gate_code'])?.toString();
    dogsOnSite = TechnicianVisitDetailResModel._toBool(
      json['dogsOnSite'] ?? json['dogs_on_site'],
    );
    accessNotes = (json['accessNotes'] ?? json['access_notes'])?.toString();
  }
}

class VisitPoolModel {
  String? id;
  String? name;
  num? volumeGallons;
  String? sanitizer;
  String? surface;

  VisitPoolModel({
    this.id,
    this.name,
    this.volumeGallons,
    this.sanitizer,
    this.surface,
  });

  VisitPoolModel.fromJson(Map<String, dynamic> json) {
    id = (json['id'] ?? json['poolId'] ?? json['pool_id'])?.toString();
    name = json['name']?.toString();
    volumeGallons = TechnicianVisitDetailResModel._toNum(
      json['volumeGallons'] ?? json['volume_gallons'],
    );
    sanitizer = json['sanitizer']?.toString();
    surface = json['surface']?.toString();
  }
}

class VisitCountsModel {
  int? serviceHistory;
  int? itemsNeeded;
  int? workOrders;

  VisitCountsModel({
    this.serviceHistory,
    this.itemsNeeded,
    this.workOrders,
  });

  VisitCountsModel.fromJson(Map<String, dynamic> json) {
    serviceHistory = TechnicianVisitDetailResModel._toInt(
      json['serviceHistory'] ?? json['service_history'],
    );
    itemsNeeded = TechnicianVisitDetailResModel._toInt(
      json['itemsNeeded'] ?? json['items_needed'],
    );
    workOrders = TechnicianVisitDetailResModel._toInt(
      json['workOrders'] ?? json['work_orders'],
    );
  }
}

class VisitChecklistModel {
  String? templateName;
  List<VisitChecklistItemModel>? items;
  int? requiredDone;
  int? requiredTotal;

  VisitChecklistModel({
    this.templateName,
    this.items,
    this.requiredDone,
    this.requiredTotal,
  });

  VisitChecklistModel.fromJson(Map<String, dynamic> json) {
    templateName =
        (json['templateName'] ?? json['template_name'])?.toString();
    if (json['items'] is List) {
      items = (json['items'] as List)
          .whereType<Map<String, dynamic>>()
          .map(VisitChecklistItemModel.fromJson)
          .toList();
    } else {
      items = [];
    }
    requiredDone = TechnicianVisitDetailResModel._toInt(
      json['requiredDone'] ?? json['required_done'],
    );
    requiredTotal = TechnicianVisitDetailResModel._toInt(
      json['requiredTotal'] ?? json['required_total'],
    );
  }
}

class VisitChecklistItemModel {
  String? id;
  String? section;
  String? label;
  bool? requiredField;
  bool? requiresPhoto;
  bool? customerSpecific;
  bool? done;
  bool? skipped;
  String? skipReason;
  String? mediaId;

  VisitChecklistItemModel({
    this.id,
    this.section,
    this.label,
    this.requiredField,
    this.requiresPhoto,
    this.customerSpecific,
    this.done,
    this.skipped,
    this.skipReason,
    this.mediaId,
  });

  VisitChecklistItemModel.fromJson(Map<String, dynamic> json) {
    id = json['id']?.toString();
    section = json['section']?.toString();
    label = json['label']?.toString();
    requiredField = TechnicianVisitDetailResModel._toBool(json['required']);
    requiresPhoto = TechnicianVisitDetailResModel._toBool(
      json['requiresPhoto'] ?? json['requires_photo'],
    );
    customerSpecific = TechnicianVisitDetailResModel._toBool(
      json['customerSpecific'] ?? json['customer_specific'],
    );
    done = TechnicianVisitDetailResModel._toBool(json['done']);
    skipped = TechnicianVisitDetailResModel._toBool(json['skipped']);
    skipReason = (json['skipReason'] ?? json['skip_reason'])?.toString();
    mediaId = (json['mediaId'] ?? json['media_id'])?.toString();
  }
}

class VisitReadingModel {
  String? code;
  String? label;
  String? group;
  String? unit;
  VisitRangeModel? target;
  VisitRangeModel? allowed;
  num? step;
  bool? requiredField;
  num? value;
  bool? isOutOfRange;
  num? lastValue;

  VisitReadingModel({
    this.code,
    this.label,
    this.group,
    this.unit,
    this.target,
    this.allowed,
    this.step,
    this.requiredField,
    this.value,
    this.isOutOfRange,
    this.lastValue,
  });

  VisitReadingModel.fromJson(Map<String, dynamic> json) {
    code = json['code']?.toString();
    label = json['label']?.toString();
    group = json['group']?.toString();
    unit = json['unit']?.toString();
    target = json['target'] is Map<String, dynamic>
        ? VisitRangeModel.fromJson(json['target'] as Map<String, dynamic>)
        : null;
    allowed = json['allowed'] is Map<String, dynamic>
        ? VisitRangeModel.fromJson(json['allowed'] as Map<String, dynamic>)
        : null;
    step = TechnicianVisitDetailResModel._toNum(json['step']);
    requiredField = TechnicianVisitDetailResModel._toBool(json['required']);
    value = TechnicianVisitDetailResModel._toNum(json['value']);
    isOutOfRange = TechnicianVisitDetailResModel._toBool(
      json['isOutOfRange'] ?? json['is_out_of_range'],
    );
    lastValue = TechnicianVisitDetailResModel._toNum(
      json['lastValue'] ?? json['last_value'],
    );
  }
}

class VisitRangeModel {
  num? min;
  num? max;

  VisitRangeModel({this.min, this.max});

  VisitRangeModel.fromJson(Map<String, dynamic> json) {
    min = TechnicianVisitDetailResModel._toNum(json['min']);
    max = TechnicianVisitDetailResModel._toNum(json['max']);
  }
}

class VisitSignatureModel {
  String? name;
  bool? captured;

  VisitSignatureModel({this.name, this.captured});

  VisitSignatureModel.fromJson(Map<String, dynamic> json) {
    name = json['name']?.toString();
    captured = TechnicianVisitDetailResModel._toBool(json['captured']);
  }
}

class VisitChargesModel {
  List<VisitChargeLineModel>? lines;
  int? totalInCents;

  VisitChargesModel({this.lines, this.totalInCents});

  VisitChargesModel.fromJson(Map<String, dynamic> json) {
    if (json['lines'] is List) {
      lines = (json['lines'] as List)
          .whereType<Map<String, dynamic>>()
          .map(VisitChargeLineModel.fromJson)
          .toList();
    } else {
      lines = [];
    }
    totalInCents = TechnicianVisitDetailResModel._toInt(
      json['totalInCents'] ?? json['total_in_cents'],
    );
  }
}

class VisitChargeLineModel {
  String? label;
  int? amountInCents;

  VisitChargeLineModel({this.label, this.amountInCents});

  VisitChargeLineModel.fromJson(Map<String, dynamic> json) {
    label = json['label']?.toString();
    amountInCents = TechnicianVisitDetailResModel._toInt(
      json['amountInCents'] ?? json['amount_in_cents'],
    );
  }
}
