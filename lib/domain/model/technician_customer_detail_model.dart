class TechnicianCustomerDetailResModel {
  final bool? success;
  final String? message;
  final TechnicianCustomerDetailData? data;

  TechnicianCustomerDetailResModel({
    this.success,
    this.message,
    this.data,
  });

  factory TechnicianCustomerDetailResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianCustomerDetailResModel();
    return TechnicianCustomerDetailResModel(
      success: _parseBool(map['success']),
      message: map['message']?.toString(),
      data: map['data'] != null
          ? TechnicianCustomerDetailData.fromJson(map['data'])
          : (map.containsKey('id') || map.containsKey('pools')
              ? TechnicianCustomerDetailData.fromJson(map)
              : null),
    );
  }
}

class TechnicianCustomerDetailData {
  final String? id;
  final String? name;
  final String? phone;
  final String? email;
  final bool active;
  final List<CustomerDetailPoolModel> pools;
  final CustomerDetailVisitSummaryModel? lastVisit;
  final CustomerDetailVisitSummaryModel? nextVisit;
  final int openWorkOrders;
  final int itemsNeeded;

  TechnicianCustomerDetailData({
    this.id,
    this.name,
    this.phone,
    this.email,
    this.active = true,
    this.pools = const [],
    this.lastVisit,
    this.nextVisit,
    this.openWorkOrders = 0,
    this.itemsNeeded = 0,
  });

  factory TechnicianCustomerDetailData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianCustomerDetailData();

    final rawPools = map['pools'];
    final pools = rawPools is List
        ? rawPools.map(CustomerDetailPoolModel.fromJson).toList()
        : <CustomerDetailPoolModel>[];

    final rawLastVisit = map['lastVisit'] ?? map['last_visit'];
    final rawNextVisit = map['nextVisit'] ?? map['next_visit'];

    return TechnicianCustomerDetailData(
      id: map['id']?.toString(),
      name: map['name']?.toString(),
      phone: map['phone']?.toString(),
      email: map['email']?.toString(),
      active: _parseBool(map['active']) ?? true,
      pools: pools,
      lastVisit: rawLastVisit != null
          ? CustomerDetailVisitSummaryModel.fromJson(rawLastVisit)
          : null,
      nextVisit: rawNextVisit != null
          ? CustomerDetailVisitSummaryModel.fromJson(rawNextVisit)
          : null,
      openWorkOrders:
          _parseInt(map['openWorkOrders'] ?? map['open_work_orders']) ?? 0,
      itemsNeeded:
          _parseInt(map['itemsNeeded'] ?? map['items_needed']) ?? 0,
    );
  }
}

class CustomerDetailPoolModel {
  final String? id;
  final String? name;
  final num? volumeGallons;
  final String? sanitizer;
  final String? surface;
  final int? healthScore;
  final CustomerPoolAddressModel? address;
  final CustomerPoolAccessModel? access;
  final CustomerPoolPlanModel? plan;

  CustomerDetailPoolModel({
    this.id,
    this.name,
    this.volumeGallons,
    this.sanitizer,
    this.surface,
    this.healthScore,
    this.address,
    this.access,
    this.plan,
  });

  factory CustomerDetailPoolModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return CustomerDetailPoolModel();

    return CustomerDetailPoolModel(
      id: map['id']?.toString(),
      name: map['name']?.toString(),
      volumeGallons: _parseNum(map['volumeGallons'] ?? map['volume_gallons']),
      sanitizer: map['sanitizer']?.toString(),
      surface: map['surface']?.toString(),
      healthScore: _parseInt(map['healthScore'] ?? map['health_score']),
      address: map['address'] != null
          ? CustomerPoolAddressModel.fromJson(map['address'])
          : null,
      access: map['access'] != null
          ? CustomerPoolAccessModel.fromJson(map['access'])
          : null,
      plan: map['plan'] != null
          ? CustomerPoolPlanModel.fromJson(map['plan'])
          : null,
    );
  }
}

class CustomerPoolAddressModel {
  final String? line1;
  final String? line2;
  final String? city;
  final String? state;
  final String? zip;
  final double? lat;
  final double? lng;

  CustomerPoolAddressModel({
    this.line1,
    this.line2,
    this.city,
    this.state,
    this.zip,
    this.lat,
    this.lng,
  });

  factory CustomerPoolAddressModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return CustomerPoolAddressModel();
    return CustomerPoolAddressModel(
      line1: map['line1']?.toString(),
      line2: map['line2']?.toString(),
      city: map['city']?.toString(),
      state: map['state']?.toString(),
      zip: map['zip']?.toString(),
      lat: _parseDouble(map['lat']),
      lng: _parseDouble(map['lng']),
    );
  }

  String get displayLine {
    final l1 = line1?.trim() ?? '';
    if (l1.isNotEmpty) return l1;
    final parts = [city, state, zip]
        .map((e) => e?.trim() ?? '')
        .where((e) => e.isNotEmpty)
        .toList();
    return parts.isNotEmpty ? parts.join(', ') : '';
  }
}

class CustomerPoolAccessModel {
  final String? gateCode;
  final bool? dogsOnSite;
  final String? accessNotes;

  CustomerPoolAccessModel({
    this.gateCode,
    this.dogsOnSite,
    this.accessNotes,
  });

  factory CustomerPoolAccessModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return CustomerPoolAccessModel();
    return CustomerPoolAccessModel(
      gateCode: (map['gateCode'] ?? map['gate_code'])?.toString(),
      dogsOnSite: _parseBool(map['dogsOnSite'] ?? map['dogs_on_site']),
      accessNotes: (map['accessNotes'] ?? map['access_notes'])?.toString(),
    );
  }
}

class CustomerPoolPlanModel {
  final String? status;
  final String? frequency;
  final String? serviceDay;
  final int? priceInCents;

  CustomerPoolPlanModel({
    this.status,
    this.frequency,
    this.serviceDay,
    this.priceInCents,
  });

  factory CustomerPoolPlanModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return CustomerPoolPlanModel();
    return CustomerPoolPlanModel(
      status: map['status']?.toString(),
      frequency: map['frequency']?.toString(),
      serviceDay: (map['serviceDay'] ?? map['service_day'])?.toString(),
      priceInCents: _parseInt(map['priceInCents'] ?? map['price_in_cents']),
    );
  }
}

class CustomerDetailVisitSummaryModel {
  final String? visitId;
  final String? date;
  final String? status;
  final String? technicianName;

  CustomerDetailVisitSummaryModel({
    this.visitId,
    this.date,
    this.status,
    this.technicianName,
  });

  factory CustomerDetailVisitSummaryModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return CustomerDetailVisitSummaryModel();
    return CustomerDetailVisitSummaryModel(
      visitId: (map['visitId'] ?? map['visit_id'] ?? map['id'])?.toString(),
      date: map['date']?.toString(),
      status: map['status']?.toString(),
      technicianName:
          (map['technicianName'] ?? map['technician_name'])?.toString(),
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

double? _parseDouble(dynamic val) {
  if (val is double) return val;
  if (val is int) return val.toDouble();
  if (val is String) return double.tryParse(val.trim());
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
