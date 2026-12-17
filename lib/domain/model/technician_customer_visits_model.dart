class TechnicianCustomerVisitsResModel {
  final bool? success;
  final String? message;
  final TechnicianCustomerVisitsData? data;

  TechnicianCustomerVisitsResModel({
    this.success,
    this.message,
    this.data,
  });

  factory TechnicianCustomerVisitsResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianCustomerVisitsResModel();
    return TechnicianCustomerVisitsResModel(
      success: _parseBool(map['success']),
      message: map['message']?.toString(),
      data: map['data'] != null
          ? TechnicianCustomerVisitsData.fromJson(map['data'])
          : (map.containsKey('visits')
              ? TechnicianCustomerVisitsData.fromJson(map)
              : null),
    );
  }
}

class TechnicianCustomerVisitsData {
  final String? customerName;
  final String? range;
  final List<TechnicianCustomerVisitHistoryItem> visits;
  final String? nextBefore;

  TechnicianCustomerVisitsData({
    this.customerName,
    this.range,
    this.visits = const [],
    this.nextBefore,
  });

  factory TechnicianCustomerVisitsData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianCustomerVisitsData();

    final rawVisits = map['visits'];
    final visits = rawVisits is List
        ? rawVisits.map(TechnicianCustomerVisitHistoryItem.fromJson).toList()
        : <TechnicianCustomerVisitHistoryItem>[];

    final rawNext = (map['nextBefore'] ?? map['next_before'])?.toString().trim();

    return TechnicianCustomerVisitsData(
      customerName:
          (map['customerName'] ?? map['customer_name'])?.toString(),
      range: map['range']?.toString(),
      visits: visits,
      nextBefore: (rawNext != null && rawNext.isNotEmpty) ? rawNext : null,
    );
  }
}

class TechnicianCustomerVisitHistoryItem {
  final String? visitId;
  final String? date;
  final String? technicianName;
  final int? tasksDone;
  final int? tasksTotal;
  final num? freeChlorine;
  final num? ph;

  TechnicianCustomerVisitHistoryItem({
    this.visitId,
    this.date,
    this.technicianName,
    this.tasksDone,
    this.tasksTotal,
    this.freeChlorine,
    this.ph,
  });

  factory TechnicianCustomerVisitHistoryItem.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianCustomerVisitHistoryItem();

    return TechnicianCustomerVisitHistoryItem(
      visitId: (map['visitId'] ?? map['visit_id'] ?? map['id'])?.toString(),
      date: map['date']?.toString(),
      technicianName:
          (map['technicianName'] ?? map['technician_name'])?.toString(),
      tasksDone: _parseInt(map['tasksDone'] ?? map['tasks_done']),
      tasksTotal: _parseInt(map['tasksTotal'] ?? map['tasks_total']),
      freeChlorine: _parseNum(map['freeChlorine'] ?? map['free_chlorine']),
      ph: _parseNum(map['ph']),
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
