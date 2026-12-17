class TechnicianVisitReportResModel {
  final bool? success;
  final String? message;
  final TechnicianVisitReportData? data;

  TechnicianVisitReportResModel({
    this.success,
    this.message,
    this.data,
  });

  factory TechnicianVisitReportResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianVisitReportResModel();
    return TechnicianVisitReportResModel(
      success: _parseBool(map['success']),
      message: map['message']?.toString(),
      data: map['data'] != null
          ? TechnicianVisitReportData.fromJson(map['data'])
          : (map.containsKey('readings') ||
                  map.containsKey('chemicalsAdded') ||
                  map.containsKey('photos')
              ? TechnicianVisitReportData.fromJson(map)
              : null),
    );
  }
}

class TechnicianVisitReportData {
  final String? id;
  final String? date;
  final String? customerName;
  final String? technicianName;
  final int? onSiteMinutes;
  final String? arrivedAt;
  final String? completedAt;
  final int? tasksDone;
  final int? tasksTotal;
  final VisitReportSignature? signature;
  final List<VisitReportInstalledItem> itemsInstalled;
  final List<VisitReportReadingItem> readings;
  final List<VisitReportChemicalItem> chemicalsAdded;
  final List<VisitReportPhotoItem> photos;
  final String? note;
  final VisitReportCustomerReport? customerReport;
  final bool? readOnly;

  TechnicianVisitReportData({
    this.id,
    this.date,
    this.customerName,
    this.technicianName,
    this.onSiteMinutes,
    this.arrivedAt,
    this.completedAt,
    this.tasksDone,
    this.tasksTotal,
    this.signature,
    this.itemsInstalled = const [],
    this.readings = const [],
    this.chemicalsAdded = const [],
    this.photos = const [],
    this.note,
    this.customerReport,
    this.readOnly,
  });

  factory TechnicianVisitReportData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianVisitReportData();

    final tasksMap = _asMap(map['tasks']);
    final rawItemsInstalled =
        map['itemsInstalled'] ?? map['items_installed'];
    final rawReadings = map['readings'];
    final rawChemicals = map['chemicalsAdded'] ?? map['chemicals_added'];
    final rawPhotos = map['photos'];

    final rawNote = map['note']?.toString();

    return TechnicianVisitReportData(
      id: (map['id'] ?? map['visitId'] ?? map['visit_id'])?.toString(),
      date: map['date']?.toString(),
      customerName:
          (map['customerName'] ?? map['customer_name'])?.toString(),
      technicianName:
          (map['technicianName'] ?? map['technician_name'])?.toString(),
      onSiteMinutes:
          _parseInt(map['onSiteMinutes'] ?? map['on_site_minutes']),
      arrivedAt: (map['arrivedAt'] ?? map['arrived_at'])?.toString(),
      completedAt: (map['completedAt'] ?? map['completed_at'])?.toString(),
      tasksDone: _parseInt(
          tasksMap?['done'] ?? map['tasksDone'] ?? map['tasks_done']),
      tasksTotal: _parseInt(
          tasksMap?['total'] ?? map['tasksTotal'] ?? map['tasks_total']),
      signature: map['signature'] != null
          ? VisitReportSignature.fromJson(map['signature'])
          : null,
      itemsInstalled: rawItemsInstalled is List
          ? rawItemsInstalled.map(VisitReportInstalledItem.fromJson).toList()
          : const [],
      readings: rawReadings is List
          ? rawReadings.map(VisitReportReadingItem.fromJson).toList()
          : const [],
      chemicalsAdded: rawChemicals is List
          ? rawChemicals.map(VisitReportChemicalItem.fromJson).toList()
          : const [],
      photos: rawPhotos is List
          ? rawPhotos.map(VisitReportPhotoItem.fromJson).toList()
          : const [],
      note: (rawNote != null && rawNote.trim().isNotEmpty) ? rawNote : null,
      customerReport:
          (map['customerReport'] ?? map['customer_report']) != null
              ? VisitReportCustomerReport.fromJson(
                  map['customerReport'] ?? map['customer_report'])
              : null,
      readOnly: _parseBool(map['readOnly'] ?? map['read_only']),
    );
  }
}

class VisitReportSignature {
  final String? name;
  final bool captured;

  VisitReportSignature({
    this.name,
    this.captured = false,
  });

  factory VisitReportSignature.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return VisitReportSignature();
    return VisitReportSignature(
      name: map['name']?.toString(),
      captured: _parseBool(map['captured']) ?? false,
    );
  }
}

class VisitReportInstalledItem {
  final String? name;
  final num? quantity;
  final bool? isBilled;

  VisitReportInstalledItem({
    this.name,
    this.quantity,
    this.isBilled,
  });

  factory VisitReportInstalledItem.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return VisitReportInstalledItem();
    return VisitReportInstalledItem(
      name: map['name']?.toString(),
      quantity: _parseNum(map['quantity']),
      isBilled: _parseBool(map['isBilled'] ?? map['is_billed']),
    );
  }
}

class VisitReportReadingItem {
  final String? code;
  final String? label;
  final num? value;
  final String? unit;
  final bool isOutOfRange;

  VisitReportReadingItem({
    this.code,
    this.label,
    this.value,
    this.unit,
    this.isOutOfRange = false,
  });

  factory VisitReportReadingItem.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return VisitReportReadingItem();
    return VisitReportReadingItem(
      code: map['code']?.toString(),
      label: map['label']?.toString(),
      value: _parseNum(map['value']),
      unit: map['unit']?.toString(),
      isOutOfRange:
          _parseBool(map['isOutOfRange'] ?? map['is_out_of_range']) ?? false,
    );
  }
}

class VisitReportChemicalItem {
  final String? name;
  final num? quantity;
  final String? unit;

  VisitReportChemicalItem({
    this.name,
    this.quantity,
    this.unit,
  });

  factory VisitReportChemicalItem.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return VisitReportChemicalItem();
    return VisitReportChemicalItem(
      name: map['name']?.toString(),
      quantity: _parseNum(map['quantity']),
      unit: map['unit']?.toString(),
    );
  }
}

class VisitReportPhotoItem {
  final String? id;
  final String? kind;
  final String? subject;
  final String? clientUuid;
  final String? capturedAt;
  final num? durationSeconds;
  final int? bytes;
  final bool? visibleToCustomer;
  final String? url;

  VisitReportPhotoItem({
    this.id,
    this.kind,
    this.subject,
    this.clientUuid,
    this.capturedAt,
    this.durationSeconds,
    this.bytes,
    this.visibleToCustomer,
    this.url,
  });

  factory VisitReportPhotoItem.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return VisitReportPhotoItem();
    return VisitReportPhotoItem(
      id: map['id']?.toString(),
      kind: map['kind']?.toString(),
      subject: map['subject']?.toString(),
      clientUuid: (map['clientUuid'] ?? map['client_uuid'])?.toString(),
      capturedAt: (map['capturedAt'] ?? map['captured_at'])?.toString(),
      durationSeconds:
          _parseNum(map['durationSeconds'] ?? map['duration_seconds']),
      bytes: _parseInt(map['bytes']),
      visibleToCustomer: _parseBool(
          map['visibleToCustomer'] ?? map['visible_to_customer']),
      url: map['url']?.toString(),
    );
  }
}

class VisitReportCustomerReport {
  final String? reportUrl;
  final String? pdfUrl;
  final List<VisitReportEmailItem> emails;

  VisitReportCustomerReport({
    this.reportUrl,
    this.pdfUrl,
    this.emails = const [],
  });

  factory VisitReportCustomerReport.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return VisitReportCustomerReport();

    final rawEmails = map['emails'];
    final rawReportUrl =
        (map['reportUrl'] ?? map['report_url'])?.toString().trim();
    final rawPdfUrl = (map['pdfUrl'] ?? map['pdf_url'])?.toString().trim();

    return VisitReportCustomerReport(
      reportUrl:
          (rawReportUrl != null && rawReportUrl.isNotEmpty) ? rawReportUrl : null,
      pdfUrl: (rawPdfUrl != null && rawPdfUrl.isNotEmpty) ? rawPdfUrl : null,
      emails: rawEmails is List
          ? rawEmails.map(VisitReportEmailItem.fromJson).toList()
          : const [],
    );
  }
}

class VisitReportEmailItem {
  final String? id;
  final String? templateKey;
  final String? templateName;
  final String? kind;
  final String? status;
  final String? skipReason;
  final String? error;
  final String? provider;
  final String? subject;
  final List<String> to;
  final String? createdAt;

  VisitReportEmailItem({
    this.id,
    this.templateKey,
    this.templateName,
    this.kind,
    this.status,
    this.skipReason,
    this.error,
    this.provider,
    this.subject,
    this.to = const [],
    this.createdAt,
  });

  factory VisitReportEmailItem.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return VisitReportEmailItem();

    return VisitReportEmailItem(
      id: map['id']?.toString(),
      templateKey: (map['templateKey'] ?? map['template_key'])?.toString(),
      templateName: (map['templateName'] ?? map['template_name'])?.toString(),
      kind: map['kind']?.toString(),
      status: map['status']?.toString(),
      skipReason: (map['skipReason'] ?? map['skip_reason'])?.toString(),
      error: map['error']?.toString(),
      provider: map['provider']?.toString(),
      subject: map['subject']?.toString(),
      to: _parseStringList(map['to']),
      createdAt: (map['createdAt'] ?? map['created_at'])?.toString(),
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

num? _parseNum(dynamic val) {
  if (val is num) return val;
  if (val is String) return num.tryParse(val.trim());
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

List<String> _parseStringList(dynamic val) {
  if (val is! List) return const [];
  return val
      .map((e) => e?.toString().trim() ?? '')
      .where((e) => e.isNotEmpty)
      .toList();
}
