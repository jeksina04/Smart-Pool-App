int? _parseInt(dynamic val) {
  if (val == null) return null;
  if (val is int) return val;
  if (val is num) return val.toInt();
  return int.tryParse(val.toString());
}

num? _parseNum(dynamic val) {
  if (val == null) return null;
  if (val is num) return val;
  return num.tryParse(val.toString());
}

bool? _parseBool(dynamic val) {
  if (val == null) return null;
  if (val is bool) return val;
  if (val is num) return val == 1;
  final s = val.toString().toLowerCase();
  if (s == 'true' || s == '1') return true;
  if (s == 'false' || s == '0') return false;
  return null;
}

class TechnicianTodayRoutesResModel {
  final bool? success;
  final String? message;
  final TechnicianTodayRoutesData? data;

  TechnicianTodayRoutesResModel({
    this.success,
    this.message,
    this.data,
  });

  factory TechnicianTodayRoutesResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return TechnicianTodayRoutesResModel();
      }
    }
    return TechnicianTodayRoutesResModel(
      success: _parseBool(json['success']),
      message: json['message']?.toString(),
      data: json['data'] != null
          ? TechnicianTodayRoutesData.fromJson(json['data'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (success != null) map['success'] = success;
    if (message != null) map['message'] = message;
    if (data != null) map['data'] = data!.toJson();
    return map;
  }
}

class TechnicianTodayRoutesData {
  final String? configVersion;
  final String? cachedAt;
  final List<String>? serviceDays;
  final List<RouteModel>? routes;
  final List<VisitModel>? visits;
  final List<CustomerModel>? customers;
  final List<PreviousVisitModel>? previousVisits;
  final List<ChecklistModel>? checklists;
  final List<CatalogItemModel>? catalogItems;
  final ReadingConfigModel? readingConfig;
  final DosageRulesModel? dosageRules;
  final BrandingModel? branding;
  final PermissionsModel? permissions;

  TechnicianTodayRoutesData({
    this.configVersion,
    this.cachedAt,
    this.serviceDays,
    this.routes,
    this.visits,
    this.customers,
    this.previousVisits,
    this.checklists,
    this.catalogItems,
    this.readingConfig,
    this.dosageRules,
    this.branding,
    this.permissions,
  });

  factory TechnicianTodayRoutesData.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return TechnicianTodayRoutesData();
      }
    }

    final serviceDaysRaw = json['serviceDays'] ?? json['service_days'];
    final previousVisitsRaw = json['previousVisits'] ?? json['previous_visits'];
    final catalogItemsRaw = json['catalogItems'] ?? json['catalog_items'];
    final readingConfigRaw = json['readingConfig'] ?? json['reading_config'];
    final dosageRulesRaw = json['dosageRules'] ?? json['dosage_rules'];

    return TechnicianTodayRoutesData(
      configVersion: (json['configVersion'] ?? json['config_version'])?.toString(),
      cachedAt: (json['cachedAt'] ?? json['cached_at'])?.toString(),
      serviceDays: (serviceDaysRaw as List?)?.map((e) => e.toString()).toList(),
      routes: (json['routes'] as List?)
          ?.map((e) => RouteModel.fromJson(e))
          .toList(),
      visits: (json['visits'] as List?)
          ?.map((e) => VisitModel.fromJson(e))
          .toList(),
      customers: (json['customers'] as List?)
          ?.map((e) => CustomerModel.fromJson(e))
          .toList(),
      previousVisits: (previousVisitsRaw as List?)
          ?.map((e) => PreviousVisitModel.fromJson(e))
          .toList(),
      checklists: (json['checklists'] as List?)
          ?.map((e) => ChecklistModel.fromJson(e))
          .toList(),
      catalogItems: (catalogItemsRaw as List?)
          ?.map((e) => CatalogItemModel.fromJson(e))
          .toList(),
      readingConfig: readingConfigRaw != null
          ? ReadingConfigModel.fromJson(readingConfigRaw)
          : null,
      dosageRules: dosageRulesRaw != null
          ? DosageRulesModel.fromJson(dosageRulesRaw)
          : null,
      branding: json['branding'] != null
          ? BrandingModel.fromJson(json['branding'])
          : null,
      permissions: json['permissions'] != null
          ? PermissionsModel.fromJson(json['permissions'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (configVersion != null) map['configVersion'] = configVersion;
    if (cachedAt != null) map['cachedAt'] = cachedAt;
    if (serviceDays != null) map['serviceDays'] = serviceDays;
    if (routes != null) map['routes'] = routes!.map((v) => v.toJson()).toList();
    if (visits != null) map['visits'] = visits!.map((v) => v.toJson()).toList();
    if (customers != null) {
      map['customers'] = customers!.map((v) => v.toJson()).toList();
    }
    if (previousVisits != null) {
      map['previousVisits'] =
          previousVisits!.map((v) => v.toJson()).toList();
    }
    if (checklists != null) {
      map['checklists'] = checklists!.map((v) => v.toJson()).toList();
    }
    if (catalogItems != null) {
      map['catalogItems'] = catalogItems!.map((v) => v.toJson()).toList();
    }
    if (readingConfig != null) {
      map['readingConfig'] = readingConfig!.toJson();
    }
    if (dosageRules != null) map['dosageRules'] = dosageRules!.toJson();
    if (branding != null) map['branding'] = branding!.toJson();
    if (permissions != null) map['permissions'] = permissions!.toJson();
    return map;
  }

  static String? _nonEmpty(String? v) {
    final trimmed = v?.trim();
    return (trimmed != null && trimmed.isNotEmpty) ? trimmed : null;
  }

  /// Resolves visitId, poolId, and contractId across routes/stops, customers,
  /// and visits so callers entering from Today, My Day, or Customers can link
  /// seamlessly to GET /visits/{id} and GET /pools/{id}/equipment.
  StopLinkIds resolveLinkIds({
    String? visitId,
    String? poolId,
    String? contractId,
    String? customerName,
  }) {
    String? matchedStopId;
    String? matchedVisitId = _nonEmpty(visitId);
    String? matchedPoolId = _nonEmpty(poolId);
    String? matchedContractId = _nonEmpty(contractId);
    final targetName = customerName?.trim().toLowerCase() ?? '';

    for (final route in routes ?? const <RouteModel>[]) {
      for (final stop in route.stops ?? const <RouteStopModel>[]) {
        final matchVisit =
            matchedVisitId != null && stop.visitId == matchedVisitId;
        final matchContract =
            matchedContractId != null && stop.contractId == matchedContractId;
        final matchPool =
            matchedPoolId != null && stop.poolId == matchedPoolId;
        final matchName = targetName.isNotEmpty &&
            (stop.customerName ?? '').trim().toLowerCase() == targetName;
        if (matchVisit || matchContract || matchPool || matchName) {
          matchedStopId ??= _nonEmpty(stop.id);
          matchedVisitId ??= _nonEmpty(stop.visitId);
          matchedPoolId ??= _nonEmpty(stop.poolId);
          matchedContractId ??= _nonEmpty(stop.contractId);
        }
      }
    }

    for (final customer in customers ?? const <CustomerModel>[]) {
      final matchContract = matchedContractId != null &&
          customer.contractId == matchedContractId;
      final matchPool =
          matchedPoolId != null && customer.pool?.id == matchedPoolId;
      final matchName = targetName.isNotEmpty &&
          (customer.name ?? '').trim().toLowerCase() == targetName;
      if (matchContract || matchPool || matchName) {
        matchedContractId ??= _nonEmpty(customer.contractId);
        matchedPoolId ??= _nonEmpty(customer.pool?.id);
      }
    }

    for (final visit in visits ?? const <VisitModel>[]) {
      final matchVisit = matchedVisitId != null && visit.id == matchedVisitId;
      final matchContract = matchedContractId != null &&
          visit.serviceContractId == matchedContractId;
      final matchPool =
          matchedPoolId != null && visit.poolId == matchedPoolId;
      if (matchVisit || matchContract || matchPool) {
        matchedVisitId ??= _nonEmpty(visit.id);
        matchedPoolId ??= _nonEmpty(visit.poolId);
        matchedContractId ??= _nonEmpty(visit.serviceContractId);
      }
    }

    return StopLinkIds(
      stopId: matchedStopId,
      visitId: matchedVisitId,
      poolId: matchedPoolId,
      contractId: matchedContractId,
    );
  }
}

class StopLinkIds {
  final String? stopId;
  final String? visitId;
  final String? poolId;
  final String? contractId;

  const StopLinkIds({
    this.stopId,
    this.visitId,
    this.poolId,
    this.contractId,
  });
}

class RouteModel {
  final String? id;
  final String? date;
  final String? status;
  final int? publishVersion;
  final List<RouteStopModel>? stops;
  final bool? isToday;
  final String? nextStopId;
  final RouteSummaryModel? summary;

  RouteModel({
    this.id,
    this.date,
    this.status,
    this.publishVersion,
    this.stops,
    this.isToday,
    this.nextStopId,
    this.summary,
  });

  factory RouteModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return RouteModel();
      }
    }

    return RouteModel(
      id: json['id']?.toString(),
      date: json['date']?.toString(),
      status: json['status']?.toString(),
      publishVersion: _parseInt(json['publishVersion'] ?? json['publish_version']),
      stops: (json['stops'] as List?)
          ?.map((e) => RouteStopModel.fromJson(e))
          .toList(),
      isToday: _parseBool(json['isToday'] ?? json['is_today']),
      nextStopId: (json['nextStopId'] ?? json['next_stop_id'])?.toString(),
      summary: json['summary'] != null
          ? RouteSummaryModel.fromJson(json['summary'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (id != null) map['id'] = id;
    if (date != null) map['date'] = date;
    if (status != null) map['status'] = status;
    if (publishVersion != null) map['publishVersion'] = publishVersion;
    if (stops != null) map['stops'] = stops!.map((v) => v.toJson()).toList();
    if (isToday != null) map['isToday'] = isToday;
    if (nextStopId != null) map['nextStopId'] = nextStopId;
    if (summary != null) map['summary'] = summary!.toJson();
    return map;
  }
}

class RouteSummaryModel {
  final int? stopsTotal;
  final int? stopsDone;
  final num? totalMiles;
  final String? endsAt;
  final String? endsAtLabel;

  RouteSummaryModel({
    this.stopsTotal,
    this.stopsDone,
    this.totalMiles,
    this.endsAt,
    this.endsAtLabel,
  });

  factory RouteSummaryModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return RouteSummaryModel();
      }
    }
    return RouteSummaryModel(
      stopsTotal: _parseInt(json['stopsTotal'] ?? json['stops_total']),
      stopsDone: _parseInt(json['stopsDone'] ?? json['stops_done']),
      totalMiles: _parseNum(json['totalMiles'] ?? json['total_miles']),
      endsAt: (json['endsAt'] ?? json['ends_at'])?.toString(),
      endsAtLabel: (json['endsAtLabel'] ?? json['ends_at_label'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (stopsTotal != null) map['stopsTotal'] = stopsTotal;
    if (stopsDone != null) map['stopsDone'] = stopsDone;
    if (totalMiles != null) map['totalMiles'] = totalMiles;
    if (endsAt != null) map['endsAt'] = endsAt;
    if (endsAtLabel != null) map['endsAtLabel'] = endsAtLabel;
    return map;
  }
}

class RouteStopModel {
  final String? id;
  final int? sequence;
  final String? visitId;
  final String? contractId;
  final String? poolId;
  final String? estimatedArrival;
  final int? estimatedDurationMinutes;
  final String? status;
  final String? skipReason;
  final String? skippedBy;
  final bool? customerUnavailable;
  final String? kind;
  final WorkOrderSummaryModel? workOrder;
  final String? customerName;
  final JobTypeModel? jobType;
  final num? legMiles;

  RouteStopModel({
    this.id,
    this.sequence,
    this.visitId,
    this.contractId,
    this.poolId,
    this.estimatedArrival,
    this.estimatedDurationMinutes,
    this.status,
    this.skipReason,
    this.skippedBy,
    this.customerUnavailable,
    this.kind,
    this.workOrder,
    this.customerName,
    this.jobType,
    this.legMiles,
  });

  factory RouteStopModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return RouteStopModel();
      }
    }
    final workOrderRaw = json['workOrder'] ?? json['work_order'];
    final jobTypeRaw = json['jobType'] ?? json['job_type'];
    final poolRaw = json['pool'];
    final nestedPoolId = poolRaw is Map
        ? (poolRaw['id'] ?? poolRaw['poolId'] ?? poolRaw['pool_id'])
        : null;

    return RouteStopModel(
      id: json['id']?.toString(),
      sequence: _parseInt(json['sequence']),
      visitId: (json['visitId'] ?? json['visit_id'])?.toString(),
      contractId: (json['contractId'] ?? json['contract_id'])?.toString(),
      poolId: (json['poolId'] ?? json['pool_id'] ?? nestedPoolId)?.toString(),
      estimatedArrival:
          (json['estimatedArrival'] ?? json['estimated_arrival'])?.toString(),
      estimatedDurationMinutes: _parseInt(
          json['estimatedDurationMinutes'] ?? json['estimated_duration_minutes']),
      status: json['status']?.toString(),
      skipReason: (json['skipReason'] ?? json['skip_reason'])?.toString(),
      skippedBy: (json['skippedBy'] ?? json['skipped_by'])?.toString(),
      customerUnavailable: _parseBool(
          json['customerUnavailable'] ?? json['customer_unavailable']),
      kind: json['kind']?.toString(),
      workOrder: workOrderRaw != null
          ? WorkOrderSummaryModel.fromJson(workOrderRaw)
          : null,
      customerName:
          (json['customerName'] ?? json['customer_name'])?.toString(),
      jobType: jobTypeRaw != null ? JobTypeModel.fromJson(jobTypeRaw) : null,
      legMiles: _parseNum(json['legMiles'] ?? json['leg_miles']),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (id != null) map['id'] = id;
    if (sequence != null) map['sequence'] = sequence;
    if (visitId != null) map['visitId'] = visitId;
    if (contractId != null) map['contractId'] = contractId;
    if (poolId != null) map['poolId'] = poolId;
    if (estimatedArrival != null) map['estimatedArrival'] = estimatedArrival;
    if (estimatedDurationMinutes != null) {
      map['estimatedDurationMinutes'] = estimatedDurationMinutes;
    }
    if (status != null) map['status'] = status;
    if (skipReason != null) map['skipReason'] = skipReason;
    if (skippedBy != null) map['skippedBy'] = skippedBy;
    if (customerUnavailable != null) {
      map['customerUnavailable'] = customerUnavailable;
    }
    if (kind != null) map['kind'] = kind;
    if (workOrder != null) map['workOrder'] = workOrder!.toJson();
    if (customerName != null) map['customerName'] = customerName;
    if (jobType != null) map['jobType'] = jobType!.toJson();
    if (legMiles != null) map['legMiles'] = legMiles;
    return map;
  }
}

class WorkOrderSummaryModel {
  final String? id;
  final String? number;
  final String? title;

  WorkOrderSummaryModel({
    this.id,
    this.number,
    this.title,
  });

  factory WorkOrderSummaryModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return WorkOrderSummaryModel();
      }
    }
    return WorkOrderSummaryModel(
      id: json['id']?.toString(),
      number: json['number']?.toString(),
      title: json['title']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (id != null) map['id'] = id;
    if (number != null) map['number'] = number;
    if (title != null) map['title'] = title;
    return map;
  }
}

class JobTypeModel {
  final String? key;
  final String? label;

  JobTypeModel({this.key, this.label});

  factory JobTypeModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return JobTypeModel();
      }
    }
    return JobTypeModel(
      key: json['key']?.toString(),
      label: json['label']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (key != null) map['key'] = key;
    if (label != null) map['label'] = label;
    return map;
  }
}

class VisitModel {
  final String? id;
  final String? serviceContractId;
  final String? poolId;
  final String? technicianMembershipId;
  final String? status;
  final String? scheduledAt;
  final String? arrivedAt;
  final String? completedAt;
  final String? configVersion;
  final String? customerNotes;
  final String? officeNotes;
  final String? homeownerNote;
  final List<dynamic>? checklistItems;
  final List<dynamic>? readings;
  final List<dynamic>? media;
  final String? etag;

  VisitModel({
    this.id,
    this.serviceContractId,
    this.poolId,
    this.technicianMembershipId,
    this.status,
    this.scheduledAt,
    this.arrivedAt,
    this.completedAt,
    this.configVersion,
    this.customerNotes,
    this.officeNotes,
    this.homeownerNote,
    this.checklistItems,
    this.readings,
    this.media,
    this.etag,
  });

  factory VisitModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return VisitModel();
      }
    }
    final poolRaw = json['pool'];
    final nestedPoolId = poolRaw is Map
        ? (poolRaw['id'] ?? poolRaw['poolId'] ?? poolRaw['pool_id'])
        : null;
    return VisitModel(
      id: json['id']?.toString(),
      serviceContractId:
          (json['serviceContractId'] ?? json['service_contract_id'])?.toString(),
      poolId: (json['poolId'] ?? json['pool_id'] ?? nestedPoolId)?.toString(),
      technicianMembershipId:
          (json['technicianMembershipId'] ?? json['technician_membership_id'])
              ?.toString(),
      status: json['status']?.toString(),
      scheduledAt: (json['scheduledAt'] ?? json['scheduled_at'])?.toString(),
      arrivedAt: (json['arrivedAt'] ?? json['arrived_at'])?.toString(),
      completedAt: (json['completedAt'] ?? json['completed_at'])?.toString(),
      configVersion:
          (json['configVersion'] ?? json['config_version'])?.toString(),
      customerNotes:
          (json['customerNotes'] ?? json['customer_notes'])?.toString(),
      officeNotes: (json['officeNotes'] ?? json['office_notes'])?.toString(),
      homeownerNote:
          (json['homeownerNote'] ?? json['homeowner_note'])?.toString(),
      checklistItems:
          (json['checklistItems'] ?? json['checklist_items']) as List?,
      readings: json['readings'] as List?,
      media: json['media'] as List?,
      etag: json['etag']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (id != null) map['id'] = id;
    if (serviceContractId != null) {
      map['serviceContractId'] = serviceContractId;
    }
    if (poolId != null) map['poolId'] = poolId;
    if (technicianMembershipId != null) {
      map['technicianMembershipId'] = technicianMembershipId;
    }
    if (status != null) map['status'] = status;
    if (scheduledAt != null) map['scheduledAt'] = scheduledAt;
    if (arrivedAt != null) map['arrivedAt'] = arrivedAt;
    if (completedAt != null) map['completedAt'] = completedAt;
    if (configVersion != null) map['configVersion'] = configVersion;
    if (customerNotes != null) map['customerNotes'] = customerNotes;
    if (officeNotes != null) map['officeNotes'] = officeNotes;
    if (homeownerNote != null) map['homeownerNote'] = homeownerNote;
    if (checklistItems != null) map['checklistItems'] = checklistItems;
    if (readings != null) map['readings'] = readings;
    if (media != null) map['media'] = media;
    if (etag != null) map['etag'] = etag;
    return map;
  }
}

class CustomerModel {
  final String? contractId;
  final String? customerId;
  final String? name;
  final String? phone;
  final String? serviceType;
  final CustomerPoolModel? pool;
  final CustomerAddressModel? address;
  final List<dynamic>? extraChecklistItems;
  final int? servicePriceInCents;

  CustomerModel({
    this.contractId,
    this.customerId,
    this.name,
    this.phone,
    this.serviceType,
    this.pool,
    this.address,
    this.extraChecklistItems,
    this.servicePriceInCents,
  });

  factory CustomerModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return CustomerModel();
      }
    }
    return CustomerModel(
      contractId: (json['contractId'] ?? json['contract_id'])?.toString(),
      customerId: (json['customerId'] ?? json['customer_id'])?.toString(),
      name: json['name']?.toString(),
      phone: json['phone']?.toString(),
      serviceType: (json['serviceType'] ?? json['service_type'])?.toString(),
      pool: json['pool'] != null
          ? CustomerPoolModel.fromJson(json['pool'])
          : null,
      address: json['address'] != null
          ? CustomerAddressModel.fromJson(json['address'])
          : null,
      extraChecklistItems:
          (json['extraChecklistItems'] ?? json['extra_checklist_items'])
              as List?,
      servicePriceInCents: _parseInt(
          json['servicePriceInCents'] ?? json['service_price_in_cents']),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (contractId != null) map['contractId'] = contractId;
    if (customerId != null) map['customerId'] = customerId;
    if (name != null) map['name'] = name;
    if (phone != null) map['phone'] = phone;
    if (serviceType != null) map['serviceType'] = serviceType;
    if (pool != null) map['pool'] = pool!.toJson();
    if (address != null) map['address'] = address!.toJson();
    if (extraChecklistItems != null) {
      map['extraChecklistItems'] = extraChecklistItems;
    }
    if (servicePriceInCents != null) {
      map['servicePriceInCents'] = servicePriceInCents;
    }
    return map;
  }
}

class CustomerPoolModel {
  final String? id;
  final String? name;
  final int? volumeGallons;
  final String? sanitizer;
  final String? surface;

  CustomerPoolModel({
    this.id,
    this.name,
    this.volumeGallons,
    this.sanitizer,
    this.surface,
  });

  factory CustomerPoolModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return CustomerPoolModel();
      }
    }
    return CustomerPoolModel(
      id: json['id']?.toString(),
      name: json['name']?.toString(),
      volumeGallons: _parseInt(json['volumeGallons'] ?? json['volume_gallons']),
      sanitizer: json['sanitizer']?.toString(),
      surface: json['surface']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (id != null) map['id'] = id;
    if (name != null) map['name'] = name;
    if (volumeGallons != null) map['volumeGallons'] = volumeGallons;
    if (sanitizer != null) map['sanitizer'] = sanitizer;
    if (surface != null) map['surface'] = surface;
    return map;
  }
}

class CustomerAddressModel {
  final String? line1;
  final String? city;
  final String? state;
  final String? zip;
  final num? lat;
  final num? lng;
  final String? gateCode;
  final String? accessNotes;
  final bool? dogsOnSite;

  CustomerAddressModel({
    this.line1,
    this.city,
    this.state,
    this.zip,
    this.lat,
    this.lng,
    this.gateCode,
    this.accessNotes,
    this.dogsOnSite,
  });

  factory CustomerAddressModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return CustomerAddressModel();
      }
    }
    return CustomerAddressModel(
      line1: json['line1']?.toString(),
      city: json['city']?.toString(),
      state: json['state']?.toString(),
      zip: json['zip']?.toString(),
      lat: _parseNum(json['lat']),
      lng: _parseNum(json['lng']),
      gateCode: (json['gateCode'] ?? json['gate_code'])?.toString(),
      accessNotes: (json['accessNotes'] ?? json['access_notes'])?.toString(),
      dogsOnSite: _parseBool(json['dogsOnSite'] ?? json['dogs_on_site']),
    );
  }

  String get fullAddress {
    final parts =
        [line1, city, state, zip].where((p) => p != null && p.isNotEmpty).toList();
    return parts.join(', ');
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (line1 != null) map['line1'] = line1;
    if (city != null) map['city'] = city;
    if (state != null) map['state'] = state;
    if (zip != null) map['zip'] = zip;
    if (lat != null) map['lat'] = lat;
    if (lng != null) map['lng'] = lng;
    if (gateCode != null) map['gateCode'] = gateCode;
    if (accessNotes != null) map['accessNotes'] = accessNotes;
    if (dogsOnSite != null) map['dogsOnSite'] = dogsOnSite;
    return map;
  }
}

class PreviousVisitModel {
  final String? id;
  final String? poolId;
  final String? completedAt;
  final String? customerNotes;
  final List<ReadingItemModel>? readings;

  PreviousVisitModel({
    this.id,
    this.poolId,
    this.completedAt,
    this.customerNotes,
    this.readings,
  });

  factory PreviousVisitModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return PreviousVisitModel();
      }
    }
    return PreviousVisitModel(
      id: json['id']?.toString(),
      poolId: (json['poolId'] ?? json['pool_id'])?.toString(),
      completedAt: (json['completedAt'] ?? json['completed_at'])?.toString(),
      customerNotes:
          (json['customerNotes'] ?? json['customer_notes'])?.toString(),
      readings: (json['readings'] as List?)
          ?.map((e) => ReadingItemModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (id != null) map['id'] = id;
    if (poolId != null) map['poolId'] = poolId;
    if (completedAt != null) map['completedAt'] = completedAt;
    if (customerNotes != null) map['customerNotes'] = customerNotes;
    if (readings != null) {
      map['readings'] = readings!.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

class ReadingItemModel {
  final String? parameter;
  final num? value;
  final String? unit;

  ReadingItemModel({this.parameter, this.value, this.unit});

  factory ReadingItemModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return ReadingItemModel();
      }
    }
    return ReadingItemModel(
      parameter: json['parameter']?.toString(),
      value: _parseNum(json['value']),
      unit: json['unit']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (parameter != null) map['parameter'] = parameter;
    if (value != null) map['value'] = value;
    if (unit != null) map['unit'] = unit;
    return map;
  }
}

class ChecklistModel {
  final String? id;
  final String? name;
  final String? serviceType;
  final int? version;
  final List<ChecklistTaskItemModel>? items;

  ChecklistModel({
    this.id,
    this.name,
    this.serviceType,
    this.version,
    this.items,
  });

  factory ChecklistModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return ChecklistModel();
      }
    }
    return ChecklistModel(
      id: json['id']?.toString(),
      name: json['name']?.toString(),
      serviceType: (json['serviceType'] ?? json['service_type'])?.toString(),
      version: _parseInt(json['version']),
      items: (json['items'] as List?)
          ?.map((e) => ChecklistTaskItemModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (id != null) map['id'] = id;
    if (name != null) map['name'] = name;
    if (serviceType != null) map['serviceType'] = serviceType;
    if (version != null) map['version'] = version;
    if (items != null) map['items'] = items!.map((v) => v.toJson()).toList();
    return map;
  }
}

class ChecklistTaskItemModel {
  final String? id;
  final String? mongoId;
  final String? label;
  final bool? isRequired;
  final bool? requiresPhoto;
  final int? order;
  final String? section;

  ChecklistTaskItemModel({
    this.id,
    this.mongoId,
    this.label,
    this.isRequired,
    this.requiresPhoto,
    this.order,
    this.section,
  });

  factory ChecklistTaskItemModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return ChecklistTaskItemModel();
      }
    }
    return ChecklistTaskItemModel(
      id: json['id']?.toString(),
      mongoId: json['_id']?.toString(),
      label: json['label']?.toString(),
      isRequired: _parseBool(json['isRequired'] ?? json['is_required']),
      requiresPhoto: _parseBool(json['requiresPhoto'] ?? json['requires_photo']),
      order: _parseInt(json['order']),
      section: json['section']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (id != null) map['id'] = id;
    if (mongoId != null) map['_id'] = mongoId;
    if (label != null) map['label'] = label;
    if (isRequired != null) map['isRequired'] = isRequired;
    if (requiresPhoto != null) map['requiresPhoto'] = requiresPhoto;
    if (order != null) map['order'] = order;
    if (section != null) map['section'] = section;
    return map;
  }
}

class CatalogItemModel {
  final String? id;
  final String? name;
  final String? unit;
  final int? defaultPrice;

  CatalogItemModel({
    this.id,
    this.name,
    this.unit,
    this.defaultPrice,
  });

  factory CatalogItemModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return CatalogItemModel();
      }
    }
    return CatalogItemModel(
      id: json['id']?.toString(),
      name: json['name']?.toString(),
      unit: json['unit']?.toString(),
      defaultPrice: _parseInt(json['defaultPrice'] ?? json['default_price']),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (id != null) map['id'] = id;
    if (name != null) map['name'] = name;
    if (unit != null) map['unit'] = unit;
    if (defaultPrice != null) map['defaultPrice'] = defaultPrice;
    return map;
  }
}

class ReadingConfigModel {
  final List<ReadingConfigParamModel>? parameters;

  ReadingConfigModel({this.parameters});

  factory ReadingConfigModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return ReadingConfigModel();
      }
    }
    return ReadingConfigModel(
      parameters: (json['parameters'] as List?)
          ?.map((e) => ReadingConfigParamModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (parameters != null) {
      map['parameters'] = parameters!.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

class ReadingConfigParamModel {
  final String? code;
  final String? label;
  final String? unit;
  final num? minNormal;
  final num? maxNormal;
  final num? minAllowed;
  final num? maxAllowed;
  final num? step;
  final bool? required;
  final int? version;

  ReadingConfigParamModel({
    this.code,
    this.label,
    this.unit,
    this.minNormal,
    this.maxNormal,
    this.minAllowed,
    this.maxAllowed,
    this.step,
    this.required,
    this.version,
  });

  factory ReadingConfigParamModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return ReadingConfigParamModel();
      }
    }
    return ReadingConfigParamModel(
      code: json['code']?.toString(),
      label: json['label']?.toString(),
      unit: json['unit']?.toString(),
      minNormal: _parseNum(json['minNormal'] ?? json['min_normal']),
      maxNormal: _parseNum(json['maxNormal'] ?? json['max_normal']),
      minAllowed: _parseNum(json['minAllowed'] ?? json['min_allowed']),
      maxAllowed: _parseNum(json['maxAllowed'] ?? json['max_allowed']),
      step: _parseNum(json['step']),
      required: _parseBool(json['required']),
      version: _parseInt(json['version']),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (code != null) map['code'] = code;
    if (label != null) map['label'] = label;
    if (unit != null) map['unit'] = unit;
    if (minNormal != null) map['minNormal'] = minNormal;
    if (maxNormal != null) map['maxNormal'] = maxNormal;
    if (minAllowed != null) map['minAllowed'] = minAllowed;
    if (maxAllowed != null) map['maxAllowed'] = maxAllowed;
    if (step != null) map['step'] = step;
    if (required != null) map['required'] = required;
    if (version != null) map['version'] = version;
    return map;
  }
}

class DosageRulesModel {
  final String? version;
  final List<DosageRuleItemModel>? rules;

  DosageRulesModel({this.version, this.rules});

  factory DosageRulesModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return DosageRulesModel();
      }
    }
    return DosageRulesModel(
      version: json['version']?.toString(),
      rules: (json['rules'] as List?)
          ?.map((e) => DosageRuleItemModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (version != null) map['version'] = version;
    if (rules != null) {
      map['rules'] = rules!.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

class DosageRuleItemModel {
  final String? parameterCode;
  final String? when;
  final num? threshold;
  final num? target;
  final String? chemicalName;
  final String? unit;
  final num? factorPer10kGal;
  final num? minDose;
  final String? instructions;
  final String? warningText;

  DosageRuleItemModel({
    this.parameterCode,
    this.when,
    this.threshold,
    this.target,
    this.chemicalName,
    this.unit,
    this.factorPer10kGal,
    this.minDose,
    this.instructions,
    this.warningText,
  });

  factory DosageRuleItemModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return DosageRuleItemModel();
      }
    }
    return DosageRuleItemModel(
      parameterCode:
          (json['parameterCode'] ?? json['parameter_code'])?.toString(),
      when: json['when']?.toString(),
      threshold: _parseNum(json['threshold']),
      target: _parseNum(json['target']),
      chemicalName:
          (json['chemicalName'] ?? json['chemical_name'])?.toString(),
      unit: json['unit']?.toString(),
      factorPer10kGal:
          _parseNum(json['factorPer10kGal'] ?? json['factor_per_10k_gal']),
      minDose: _parseNum(json['minDose'] ?? json['min_dose']),
      instructions: json['instructions']?.toString(),
      warningText: (json['warningText'] ?? json['warning_text'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (parameterCode != null) map['parameterCode'] = parameterCode;
    if (when != null) map['when'] = when;
    if (threshold != null) map['threshold'] = threshold;
    if (target != null) map['target'] = target;
    if (chemicalName != null) map['chemicalName'] = chemicalName;
    if (unit != null) map['unit'] = unit;
    if (factorPer10kGal != null) map['factorPer10kGal'] = factorPer10kGal;
    if (minDose != null) map['minDose'] = minDose;
    if (instructions != null) map['instructions'] = instructions;
    if (warningText != null) map['warningText'] = warningText;
    return map;
  }
}

class BrandingModel {
  final String? tradingName;
  final String? logoUrl;
  final String? invoiceAccentColor;
  final String? phone;
  final String? email;
  final String? timezone;

  BrandingModel({
    this.tradingName,
    this.logoUrl,
    this.invoiceAccentColor,
    this.phone,
    this.email,
    this.timezone,
  });

  factory BrandingModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return BrandingModel();
      }
    }
    return BrandingModel(
      tradingName: (json['tradingName'] ?? json['trading_name'])?.toString(),
      logoUrl: (json['logoUrl'] ?? json['logo_url'])?.toString(),
      invoiceAccentColor:
          (json['invoiceAccentColor'] ?? json['invoice_accent_color'])
              ?.toString(),
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      timezone: json['timezone']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (tradingName != null) map['tradingName'] = tradingName;
    if (logoUrl != null) map['logoUrl'] = logoUrl;
    if (invoiceAccentColor != null) {
      map['invoiceAccentColor'] = invoiceAccentColor;
    }
    if (phone != null) map['phone'] = phone;
    if (email != null) map['email'] = email;
    if (timezone != null) map['timezone'] = timezone;
    return map;
  }
}

class PermissionsModel {
  final bool? showPrices;
  final bool? canOptimise;

  PermissionsModel({this.showPrices, this.canOptimise});

  factory PermissionsModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return PermissionsModel();
      }
    }
    return PermissionsModel(
      showPrices: _parseBool(json['showPrices'] ?? json['show_prices']),
      canOptimise: _parseBool(json['canOptimise'] ?? json['can_optimise']),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (showPrices != null) map['showPrices'] = showPrices;
    if (canOptimise != null) map['canOptimise'] = canOptimise;
    return map;
  }
}
