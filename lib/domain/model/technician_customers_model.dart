class TechnicianCustomersResModel {
  final bool? success;
  final String? message;
  final TechnicianCustomersData? data;

  TechnicianCustomersResModel({
    this.success,
    this.message,
    this.data,
  });

  factory TechnicianCustomersResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianCustomersResModel();
    return TechnicianCustomersResModel(
      success: _parseBool(map['success']),
      message: map['message']?.toString(),
      data: map['data'] != null
          ? TechnicianCustomersData.fromJson(map['data'])
          : (map.containsKey('customers')
              ? TechnicianCustomersData.fromJson(map)
              : null),
    );
  }
}

class TechnicianCustomersData {
  final int count;
  final List<TechnicianCustomerListItem> customers;
  final String? note;

  TechnicianCustomersData({
    this.count = 0,
    this.customers = const [],
    this.note,
  });

  factory TechnicianCustomersData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianCustomersData();

    final rawList = map['customers'];
    final items = rawList is List
        ? rawList.map(TechnicianCustomerListItem.fromJson).toList()
        : <TechnicianCustomerListItem>[];

    return TechnicianCustomersData(
      count: _parseInt(map['count']) ?? items.length,
      customers: items,
      note: map['note']?.toString(),
    );
  }
}

class TechnicianCustomerListItem {
  final String? id;
  final String? customerId;
  final String? contractId;
  final String? poolId;
  final String? name;
  final String? address;
  final String? frequency;
  final int? healthScore;
  final bool active;

  TechnicianCustomerListItem({
    this.id,
    this.customerId,
    this.contractId,
    this.poolId,
    this.name,
    this.address,
    this.frequency,
    this.healthScore,
    this.active = true,
  });

  String? get resolvedCustomerId {
    final cId = customerId?.trim();
    if (cId != null && cId.isNotEmpty) return cId;
    final direct = id?.trim();
    if (direct != null && direct.isNotEmpty) return direct;
    return null;
  }

  factory TechnicianCustomerListItem.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianCustomerListItem();

    String? formattedAddress;
    final rawAddr = map['address'];
    if (rawAddr is String) {
      final trimmed = rawAddr.trim();
      formattedAddress = trimmed.isNotEmpty ? trimmed : null;
    } else if (rawAddr is Map) {
      final addrMap = Map<String, dynamic>.from(rawAddr);
      final full = (addrMap['fullAddress'] ?? addrMap['full_address'] ?? addrMap['line1'])
          ?.toString()
          .trim();
      if (full != null && full.isNotEmpty) {
        formattedAddress = full;
      }
    }

    return TechnicianCustomerListItem(
      id: map['id']?.toString(),
      customerId: (map['customerId'] ?? map['customer_id'])?.toString(),
      contractId: (map['contractId'] ?? map['contract_id'])?.toString(),
      poolId: (map['poolId'] ?? map['pool_id'])?.toString(),
      name: map['name']?.toString(),
      address: formattedAddress,
      frequency: map['frequency']?.toString(),
      healthScore: _parseInt(map['healthScore'] ?? map['health_score']),
      active: _parseBool(map['active']) ?? true,
    );
  }
}

class CreateTechnicianCustomerResModel {
  final bool? success;
  final String? message;
  final CreateTechnicianCustomerData? data;

  CreateTechnicianCustomerResModel({
    this.success,
    this.message,
    this.data,
  });

  factory CreateTechnicianCustomerResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return CreateTechnicianCustomerResModel();
    return CreateTechnicianCustomerResModel(
      success: _parseBool(map['success']),
      message: map['message']?.toString(),
      data: map['data'] != null
          ? CreateTechnicianCustomerData.fromJson(map['data'])
          : (map.containsKey('customer')
              ? CreateTechnicianCustomerData.fromJson(map)
              : null),
    );
  }
}

class CreateTechnicianCustomerData {
  final CreatedCustomerSummary? customer;
  final dynamic invitation;
  final CreatedCustomerPlanSummary? plan;
  final String? message;

  CreateTechnicianCustomerData({
    this.customer,
    this.invitation,
    this.plan,
    this.message,
  });

  factory CreateTechnicianCustomerData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return CreateTechnicianCustomerData();
    return CreateTechnicianCustomerData(
      customer: map['customer'] != null
          ? CreatedCustomerSummary.fromJson(map['customer'])
          : null,
      invitation: map['invitation'],
      plan: map['plan'] != null
          ? CreatedCustomerPlanSummary.fromJson(map['plan'])
          : null,
      message: map['message']?.toString(),
    );
  }
}

class CreatedCustomerSummary {
  final String? id;
  final String? name;
  final String? poolId;

  CreatedCustomerSummary({
    this.id,
    this.name,
    this.poolId,
  });

  factory CreatedCustomerSummary.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return CreatedCustomerSummary();
    return CreatedCustomerSummary(
      id: map['id']?.toString(),
      name: map['name']?.toString(),
      poolId: (map['poolId'] ?? map['pool_id'])?.toString(),
    );
  }
}

class CreatedCustomerPlanSummary {
  final String? status;
  final String? frequency;
  final String? serviceDay;
  final int? proposedRateInCents;

  CreatedCustomerPlanSummary({
    this.status,
    this.frequency,
    this.serviceDay,
    this.proposedRateInCents,
  });

  factory CreatedCustomerPlanSummary.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return CreatedCustomerPlanSummary();
    return CreatedCustomerPlanSummary(
      status: map['status']?.toString(),
      frequency: map['frequency']?.toString(),
      serviceDay: (map['serviceDay'] ?? map['service_day'])?.toString(),
      proposedRateInCents: _parseInt(
        map['proposedRateInCents'] ?? map['proposed_rate_in_cents'],
      ),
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
