class TechnicianCurrentShiftResModel {
  final bool? success;
  final String? message;
  final TechnicianCurrentShiftData? data;

  TechnicianCurrentShiftResModel({
    this.success,
    this.message,
    this.data,
  });

  factory TechnicianCurrentShiftResModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return TechnicianCurrentShiftResModel();
      }
    }

    return TechnicianCurrentShiftResModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null
          ? TechnicianCurrentShiftData.fromJson(json['data'])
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

class TechnicianCurrentShiftData {
  /// "not_started" | "on_shift" | "on_break" | "ended"
  final String? status;
  final String? clockedInAt;
  final num? breaksToday;
  final num? paidTodayMinutes;
  final num? paidWeekMinutes;
  final num? onSiteTodayMinutes;
  final List<ShiftTimelineItemModel>? timeline;
  final WorkStateModel? workState;
  final List<dynamic>? statesToday;
  final bool? crossedStateLine;
  final List<dynamic>? workStateLog;
  final bool? locationSharing;
  final String? onBreakSince;

  TechnicianCurrentShiftData({
    this.status,
    this.clockedInAt,
    this.breaksToday,
    this.paidTodayMinutes,
    this.paidWeekMinutes,
    this.onSiteTodayMinutes,
    this.timeline,
    this.workState,
    this.statesToday,
    this.crossedStateLine,
    this.workStateLog,
    this.locationSharing,
    this.onBreakSince,
  });

  factory TechnicianCurrentShiftData.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return TechnicianCurrentShiftData();
      }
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
      final str = val.toString().toLowerCase();
      return str == 'true' || str == '1' || str == 'yes';
    }

    return TechnicianCurrentShiftData(
      status: (json['status'] ?? json['shift_status'])?.toString(),
      clockedInAt: (json['clockedInAt'] ?? json['clocked_in_at'])?.toString(),
      breaksToday: _parseNum(json['breaksToday'] ?? json['breaks_today']),
      paidTodayMinutes: _parseNum(json['paidTodayMinutes'] ?? json['paid_today_minutes']),
      paidWeekMinutes: _parseNum(json['paidWeekMinutes'] ?? json['paid_week_minutes']),
      onSiteTodayMinutes: _parseNum(json['onSiteTodayMinutes'] ?? json['on_site_today_minutes']),
      timeline: (json['timeline'] as List?)
          ?.map((e) => ShiftTimelineItemModel.fromJson(e))
          .toList(),
      workState: json['workState'] != null
          ? WorkStateModel.fromJson(json['workState'])
          : (json['work_state'] != null
              ? WorkStateModel.fromJson(json['work_state'])
              : null),
      statesToday: (json['statesToday'] ?? json['states_today']) as List?,
      crossedStateLine: _parseBool(json['crossedStateLine'] ?? json['crossed_state_line']),
      workStateLog: (json['workStateLog'] ?? json['work_state_log']) as List?,
      locationSharing: _parseBool(json['locationSharing'] ?? json['location_sharing']),
      onBreakSince: (json['onBreakSince'] ?? json['on_break_since'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (status != null) map['status'] = status;
    if (clockedInAt != null) map['clockedInAt'] = clockedInAt;
    if (breaksToday != null) map['breaksToday'] = breaksToday;
    if (paidTodayMinutes != null) map['paidTodayMinutes'] = paidTodayMinutes;
    if (paidWeekMinutes != null) map['paidWeekMinutes'] = paidWeekMinutes;
    if (onSiteTodayMinutes != null) map['onSiteTodayMinutes'] = onSiteTodayMinutes;
    if (timeline != null) map['timeline'] = timeline!.map((e) => e.toJson()).toList();
    if (workState != null) map['workState'] = workState!.toJson();
    if (statesToday != null) map['statesToday'] = statesToday;
    if (crossedStateLine != null) map['crossedStateLine'] = crossedStateLine;
    if (workStateLog != null) map['workStateLog'] = workStateLog;
    if (locationSharing != null) map['locationSharing'] = locationSharing;
    if (onBreakSince != null) map['onBreakSince'] = onBreakSince;
    return map;
  }
}

class ShiftTimelineItemModel {
  final String? title;
  /// "day_started" | "travel" | "task_done" | "task_open" | "task" | etc.
  final String? kind;
  final String? from;
  final String? to;
  final num? minutes;
  /// "paid" | "done" | "open" | etc.
  final String? tag;
  final String? customerName;
  final String? address;

  ShiftTimelineItemModel({
    this.title,
    this.kind,
    this.from,
    this.to,
    this.minutes,
    this.tag,
    this.customerName,
    this.address,
  });

  factory ShiftTimelineItemModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return ShiftTimelineItemModel();
      }
    }

    num? _parseNum(dynamic val) {
      if (val == null) return null;
      if (val is num) return val;
      return num.tryParse(val.toString());
    }

    return ShiftTimelineItemModel(
      title: json['title']?.toString(),
      kind: json['kind']?.toString(),
      from: json['from']?.toString(),
      to: json['to']?.toString(),
      minutes: _parseNum(json['minutes']),
      tag: json['tag']?.toString(),
      customerName: (json['customerName'] ?? json['customer_name'])?.toString(),
      address: json['address']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (title != null) map['title'] = title;
    if (kind != null) map['kind'] = kind;
    if (from != null) map['from'] = from;
    if (to != null) map['to'] = to;
    if (minutes != null) map['minutes'] = minutes;
    if (tag != null) map['tag'] = tag;
    if (customerName != null) map['customerName'] = customerName;
    if (address != null) map['address'] = address;
    return map;
  }
}

class WorkStateModel {
  final String? name;
  final String? code;
  final String? source;

  WorkStateModel({
    this.name,
    this.code,
    this.source,
  });

  factory WorkStateModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      if (json is Map) {
        json = Map<String, dynamic>.from(json);
      } else {
        return WorkStateModel();
      }
    }

    return WorkStateModel(
      name: json['name']?.toString(),
      code: json['code']?.toString(),
      source: json['source']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (name != null) map['name'] = name;
    if (code != null) map['code'] = code;
    if (source != null) map['source'] = source;
    return map;
  }
}
