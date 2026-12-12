import 'technician_pool_equipment_model.dart';
import 'technician_visit_detail_model.dart';

int? _parseBriefInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.round();
  return num.tryParse(v.toString().trim())?.round();
}

num? _parseBriefNum(dynamic v) {
  if (v == null) return null;
  if (v is num) return v;
  return num.tryParse(v.toString().trim());
}

Map<String, dynamic> _asMap(dynamic raw) {
  if (raw is Map<String, dynamic>) return raw;
  if (raw is Map) return Map<String, dynamic>.from(raw);
  return <String, dynamic>{};
}

class TechnicianVisitBriefResModel {
  bool? success;
  TechnicianVisitBriefData? data;
  String? message;
  String? error;

  TechnicianVisitBriefResModel({
    this.success,
    this.data,
    this.message,
    this.error,
  });

  TechnicianVisitBriefResModel.fromJson(dynamic raw) {
    final json = _asMap(raw);
    success = TechnicianPoolEquipmentResModel.toBool(json['success']);
    data = json['data'] is Map
        ? TechnicianVisitBriefData.fromJson(json['data'])
        : null;
    message = json['message']?.toString();
    error = json['error']?.toString();
  }
}

class TechnicianVisitBriefData {
  String? visitId;
  BriefCustomerModel? customer;
  VisitPoolModel? pool;
  List<BriefTrendModel>? trends;
  List<BriefWorkOrderModel>? openWorkOrders;
  List<BriefTruckItemModel>? onYourTruck;
  VisitAccessModel? access;
  BriefLastVisitModel? lastVisit;
  BriefAccountModel? account;

  TechnicianVisitBriefData({
    this.visitId,
    this.customer,
    this.pool,
    this.trends,
    this.openWorkOrders,
    this.onYourTruck,
    this.access,
    this.lastVisit,
    this.account,
  });

  TechnicianVisitBriefData.fromJson(dynamic raw) {
    final json = _asMap(raw);
    visitId = (json['visitId'] ?? json['visit_id'])?.toString();
    customer = json['customer'] is Map
        ? BriefCustomerModel.fromJson(json['customer'])
        : null;
    pool = json['pool'] is Map
        ? VisitPoolModel.fromJson(_asMap(json['pool']))
        : null;

    if (json['trends'] is List) {
      trends = (json['trends'] as List)
          .whereType<Map>()
          .map(BriefTrendModel.fromJson)
          .toList();
    } else {
      trends = [];
    }

    final rawWos = json['openWorkOrders'] ?? json['open_work_orders'];
    if (rawWos is List) {
      openWorkOrders =
          rawWos.whereType<Map>().map(BriefWorkOrderModel.fromJson).toList();
    } else {
      openWorkOrders = [];
    }

    final rawTruck = json['onYourTruck'] ?? json['on_your_truck'];
    if (rawTruck is List) {
      onYourTruck =
          rawTruck.whereType<Map>().map(BriefTruckItemModel.fromJson).toList();
    } else {
      onYourTruck = [];
    }

    access = json['access'] is Map
        ? VisitAccessModel.fromJson(_asMap(json['access']))
        : null;

    final rawLast = json['lastVisit'] ?? json['last_visit'];
    lastVisit =
        rawLast is Map ? BriefLastVisitModel.fromJson(rawLast) : null;

    account = json['account'] is Map
        ? BriefAccountModel.fromJson(json['account'])
        : null;
  }
}

class BriefCustomerModel {
  String? id;
  String? name;

  BriefCustomerModel({this.id, this.name});

  BriefCustomerModel.fromJson(dynamic raw) {
    final json = _asMap(raw);
    id = json['id']?.toString();
    name = json['name']?.toString();
  }
}

class BriefTrendModel {
  String? parameter;
  String? label;
  String? direction;
  int? visits;
  String? note;
  List<BriefTrendPointModel>? series;

  BriefTrendModel({
    this.parameter,
    this.label,
    this.direction,
    this.visits,
    this.note,
    this.series,
  });

  BriefTrendModel.fromJson(dynamic raw) {
    final json = _asMap(raw);
    parameter = json['parameter']?.toString();
    label = json['label']?.toString();
    direction = json['direction']?.toString();
    visits = _parseBriefInt(json['visits']);
    note = (json['note'] ?? json['summary'] ?? json['description'])?.toString();
    if (json['series'] is List) {
      series = (json['series'] as List)
          .whereType<Map>()
          .map(BriefTrendPointModel.fromJson)
          .toList();
    } else {
      series = [];
    }
  }
}

class BriefTrendPointModel {
  String? date;
  num? value;

  BriefTrendPointModel({this.date, this.value});

  BriefTrendPointModel.fromJson(dynamic raw) {
    final json = _asMap(raw);
    date = json['date']?.toString();
    value = _parseBriefNum(json['value']);
  }
}

class BriefWorkOrderModel {
  String? id;
  String? number;
  String? title;
  String? type;
  String? status;
  String? scheduledDate;
  bool? doToday;
  String? customerNote;

  BriefWorkOrderModel({
    this.id,
    this.number,
    this.title,
    this.type,
    this.status,
    this.scheduledDate,
    this.doToday,
    this.customerNote,
  });

  BriefWorkOrderModel.fromJson(dynamic raw) {
    final json = _asMap(raw);
    id = json['id']?.toString();
    number = json['number']?.toString();
    title = json['title']?.toString();
    type = json['type']?.toString();
    status = json['status']?.toString();
    scheduledDate =
        (json['scheduledDate'] ?? json['scheduled_date'])?.toString();
    doToday = TechnicianPoolEquipmentResModel.toBool(
        json['doToday'] ?? json['do_today']);
    customerNote =
        (json['customerNote'] ?? json['customer_note'])?.toString();
  }
}

class BriefTruckItemModel {
  String? id;
  String? name;
  num? quantity;
  String? status;

  BriefTruckItemModel({this.id, this.name, this.quantity, this.status});

  BriefTruckItemModel.fromJson(dynamic raw) {
    final json = _asMap(raw);
    id = json['id']?.toString();
    name = json['name']?.toString();
    quantity = _parseBriefNum(json['quantity']);
    status = json['status']?.toString();
  }
}

class BriefLastVisitModel {
  String? id;
  String? date;
  String? technicianName;
  int? tasksCompleted;
  int? tasksTotal;
  int? photos;
  String? notes;

  BriefLastVisitModel({
    this.id,
    this.date,
    this.technicianName,
    this.tasksCompleted,
    this.tasksTotal,
    this.photos,
    this.notes,
  });

  BriefLastVisitModel.fromJson(dynamic raw) {
    final json = _asMap(raw);
    id = (json['id'] ?? json['visitId'] ?? json['visit_id'])?.toString();
    date = json['date']?.toString();
    technicianName =
        (json['technicianName'] ?? json['technician_name'])?.toString();
    tasksCompleted =
        _parseBriefInt(json['tasksCompleted'] ?? json['tasks_completed']);
    tasksTotal = _parseBriefInt(json['tasksTotal'] ?? json['tasks_total']);
    photos = _parseBriefInt(json['photos']);
    notes = json['notes']?.toString();
  }
}

class BriefAccountModel {
  bool? inGoodStanding;

  BriefAccountModel({this.inGoodStanding});

  BriefAccountModel.fromJson(dynamic raw) {
    final json = _asMap(raw);
    inGoodStanding = TechnicianPoolEquipmentResModel.toBool(
        json['inGoodStanding'] ?? json['in_good_standing']);
  }
}
