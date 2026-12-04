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

class TechnicianOptimizeRouteResModel {
  final bool? success;
  final String? message;
  final TechnicianOptimizeRouteData? data;

  TechnicianOptimizeRouteResModel({
    this.success,
    this.message,
    this.data,
  });

  factory TechnicianOptimizeRouteResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return TechnicianOptimizeRouteResModel();
      }
    }
    return TechnicianOptimizeRouteResModel(
      success: _parseBool(json['success']),
      message: json['message']?.toString(),
      data: json['data'] != null
          ? TechnicianOptimizeRouteData.fromJson(json['data'])
          : null,
    );
  }
}

class TechnicianOptimizeRouteData {
  final String? routeId;
  final int? stopsDone;
  final int? stopsTotal;
  final OptimizeRouteMetrics? nowMetrics;
  final OptimizeRouteMetrics? optimised;
  final OptimizeSavedMetrics? saved;
  final bool? changed;
  final List<OptimizeOrderItem>? order;
  final List<String>? proposedStopIds;
  final List<OptimizeReasonItem>? reasons;
  final String? note;

  TechnicianOptimizeRouteData({
    this.routeId,
    this.stopsDone,
    this.stopsTotal,
    this.nowMetrics,
    this.optimised,
    this.saved,
    this.changed,
    this.order,
    this.proposedStopIds,
    this.reasons,
    this.note,
  });

  factory TechnicianOptimizeRouteData.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return TechnicianOptimizeRouteData();
      }
    }

    final optimisedRaw = json['optimised'] ?? json['optimized'];
    final proposedRaw = json['proposedStopIds'] ?? json['proposed_stop_ids'];

    return TechnicianOptimizeRouteData(
      routeId: (json['routeId'] ?? json['route_id'])?.toString(),
      stopsDone: _parseInt(json['stopsDone'] ?? json['stops_done']),
      stopsTotal: _parseInt(json['stopsTotal'] ?? json['stops_total']),
      nowMetrics: json['now'] != null
          ? OptimizeRouteMetrics.fromJson(json['now'])
          : null,
      optimised: optimisedRaw != null
          ? OptimizeRouteMetrics.fromJson(optimisedRaw)
          : null,
      saved: json['saved'] != null
          ? OptimizeSavedMetrics.fromJson(json['saved'])
          : null,
      changed: _parseBool(json['changed']),
      order: (json['order'] as List?)
          ?.map((e) => OptimizeOrderItem.fromJson(e))
          .toList(),
      proposedStopIds:
          (proposedRaw as List?)?.map((e) => e.toString()).toList(),
      reasons: (json['reasons'] as List?)
          ?.map((e) => OptimizeReasonItem.fromJson(e))
          .toList(),
      note: json['note']?.toString(),
    );
  }
}

class OptimizeRouteMetrics {
  final num? miles;
  final String? endsAt;
  final String? endsAtLabel;

  OptimizeRouteMetrics({
    this.miles,
    this.endsAt,
    this.endsAtLabel,
  });

  factory OptimizeRouteMetrics.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return OptimizeRouteMetrics();
      }
    }
    return OptimizeRouteMetrics(
      miles: _parseNum(json['miles']),
      endsAt: (json['endsAt'] ?? json['ends_at'])?.toString(),
      endsAtLabel: (json['endsAtLabel'] ?? json['ends_at_label'])?.toString(),
    );
  }
}

class OptimizeSavedMetrics {
  final num? miles;
  final int? minutes;

  OptimizeSavedMetrics({
    this.miles,
    this.minutes,
  });

  factory OptimizeSavedMetrics.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return OptimizeSavedMetrics();
      }
    }
    return OptimizeSavedMetrics(
      miles: _parseNum(json['miles']),
      minutes: _parseInt(json['minutes']),
    );
  }
}

class OptimizeOrderItem {
  final String? stopId;
  final String? visitId;
  final int? sequence;
  final String? customerName;
  final String? status;
  final bool? moved;

  OptimizeOrderItem({
    this.stopId,
    this.visitId,
    this.sequence,
    this.customerName,
    this.status,
    this.moved,
  });

  factory OptimizeOrderItem.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return OptimizeOrderItem();
      }
    }
    return OptimizeOrderItem(
      stopId: (json['stopId'] ?? json['stop_id'])?.toString(),
      visitId: (json['visitId'] ?? json['visit_id'])?.toString(),
      sequence: _parseInt(json['sequence']),
      customerName:
          (json['customerName'] ?? json['customer_name'])?.toString(),
      status: json['status']?.toString(),
      moved: _parseBool(json['moved']),
    );
  }
}

class OptimizeReasonItem {
  final String? kind;
  final String? title;
  final String? detail;

  OptimizeReasonItem({
    this.kind,
    this.title,
    this.detail,
  });

  factory OptimizeReasonItem.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return OptimizeReasonItem();
      }
    }
    return OptimizeReasonItem(
      kind: json['kind']?.toString(),
      title: json['title']?.toString(),
      detail: json['detail']?.toString(),
    );
  }
}

class TechnicianUpdateRouteOrderResModel {
  final bool? success;
  final String? message;
  final TechnicianUpdateRouteOrderData? data;

  TechnicianUpdateRouteOrderResModel({
    this.success,
    this.message,
    this.data,
  });

  factory TechnicianUpdateRouteOrderResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return TechnicianUpdateRouteOrderResModel();
      }
    }
    return TechnicianUpdateRouteOrderResModel(
      success: _parseBool(json['success']),
      message: json['message']?.toString(),
      data: json['data'] != null
          ? TechnicianUpdateRouteOrderData.fromJson(json['data'])
          : null,
    );
  }
}

class TechnicianUpdateRouteOrderData {
  final String? routeId;
  final num? miles;
  final String? endsAt;
  final String? endsAtLabel;
  final List<OptimizeOrderItem>? order;
  final String? message;

  TechnicianUpdateRouteOrderData({
    this.routeId,
    this.miles,
    this.endsAt,
    this.endsAtLabel,
    this.order,
    this.message,
  });

  factory TechnicianUpdateRouteOrderData.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return TechnicianUpdateRouteOrderData();
      }
    }
    return TechnicianUpdateRouteOrderData(
      routeId: (json['routeId'] ?? json['route_id'])?.toString(),
      miles: _parseNum(json['miles']),
      endsAt: (json['endsAt'] ?? json['ends_at'])?.toString(),
      endsAtLabel: (json['endsAtLabel'] ?? json['ends_at_label'])?.toString(),
      order: (json['order'] as List?)
          ?.map((e) => OptimizeOrderItem.fromJson(e))
          .toList(),
      message: json['message']?.toString(),
    );
  }
}

