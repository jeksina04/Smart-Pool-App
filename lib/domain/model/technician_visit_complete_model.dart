class CompleteVisitChecklistSummary {
  final int done;
  final int total;

  const CompleteVisitChecklistSummary({
    this.done = 0,
    this.total = 0,
  });

  factory CompleteVisitChecklistSummary.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const CompleteVisitChecklistSummary();
    return CompleteVisitChecklistSummary(
      done: _parseInt(map['done']) ?? 0,
      total: _parseInt(map['total']) ?? 0,
    );
  }
}

class CompleteVisitSummary {
  final CompleteVisitChecklistSummary? checklist;
  final int? readings;
  final int? photos;
  final bool? signed;

  const CompleteVisitSummary({
    this.checklist,
    this.readings,
    this.photos,
    this.signed,
  });

  factory CompleteVisitSummary.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const CompleteVisitSummary();
    return CompleteVisitSummary(
      checklist: map['checklist'] != null
          ? CompleteVisitChecklistSummary.fromJson(map['checklist'])
          : null,
      readings: _parseInt(map['readings']),
      photos: _parseInt(map['photos']),
      signed: _parseBool(map['signed']),
    );
  }
}

class CompleteVisitChargeLine {
  final String? label;
  final int? amountInCents;

  const CompleteVisitChargeLine({this.label, this.amountInCents});

  factory CompleteVisitChargeLine.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const CompleteVisitChargeLine();
    return CompleteVisitChargeLine(
      label: map['label']?.toString(),
      amountInCents: _parseInt(map['amountInCents'] ?? map['amount_in_cents']),
    );
  }
}

class CompleteVisitCharges {
  final List<CompleteVisitChargeLine> lines;
  final int? totalInCents;

  const CompleteVisitCharges({
    this.lines = const [],
    this.totalInCents,
  });

  factory CompleteVisitCharges.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const CompleteVisitCharges();
    final rawLines = map['lines'];
    final lines = rawLines is List
        ? rawLines.map(CompleteVisitChargeLine.fromJson).toList()
        : const <CompleteVisitChargeLine>[];
    return CompleteVisitCharges(
      lines: lines,
      totalInCents: _parseInt(map['totalInCents'] ?? map['total_in_cents']),
    );
  }
}

class CompleteVisitReportEmail {
  final bool willEmail;
  final List<String> to;
  final String? reason;
  final String? reportUrl;

  const CompleteVisitReportEmail({
    this.willEmail = false,
    this.to = const [],
    this.reason,
    this.reportUrl,
  });

  factory CompleteVisitReportEmail.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const CompleteVisitReportEmail();
    final rawTo = map['to'];
    final toList = rawTo is List
        ? rawTo
            .map((e) => e?.toString().trim() ?? '')
            .where((e) => e.isNotEmpty)
            .toList()
        : const <String>[];
    return CompleteVisitReportEmail(
      willEmail: _parseBool(map['willEmail'] ?? map['will_email']) ?? false,
      to: toList,
      reason: map['reason']?.toString(),
      reportUrl: (map['reportUrl'] ?? map['report_url'])?.toString(),
    );
  }
}

class CompleteVisitNextStop {
  final String? stopId;
  final String? visitId;
  final String? customerName;

  const CompleteVisitNextStop({
    this.stopId,
    this.visitId,
    this.customerName,
  });

  factory CompleteVisitNextStop.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const CompleteVisitNextStop();
    return CompleteVisitNextStop(
      stopId: (map['stopId'] ?? map['stop_id'])?.toString(),
      visitId: (map['visitId'] ?? map['visit_id'])?.toString(),
      customerName: (map['customerName'] ?? map['customer_name'])?.toString(),
    );
  }
}

class CompleteVisitData {
  final String? visitId;
  final String? status;
  final String? completedAt;
  final CompleteVisitSummary? summary;
  final CompleteVisitCharges? charges;
  final bool? customerNotified;
  final CompleteVisitReportEmail? reportEmail;
  final bool onTheWaySent;
  final CompleteVisitNextStop? nextStop;

  const CompleteVisitData({
    this.visitId,
    this.status,
    this.completedAt,
    this.summary,
    this.charges,
    this.customerNotified,
    this.reportEmail,
    this.onTheWaySent = false,
    this.nextStop,
  });

  factory CompleteVisitData.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const CompleteVisitData();
    return CompleteVisitData(
      visitId: (map['visitId'] ?? map['visit_id'])?.toString(),
      status: map['status']?.toString(),
      completedAt: (map['completedAt'] ?? map['completed_at'])?.toString(),
      summary: map['summary'] != null
          ? CompleteVisitSummary.fromJson(map['summary'])
          : null,
      charges: map['charges'] != null
          ? CompleteVisitCharges.fromJson(map['charges'])
          : null,
      customerNotified:
          _parseBool(map['customerNotified'] ?? map['customer_notified']),
      reportEmail: (map['reportEmail'] ?? map['report_email']) != null
          ? CompleteVisitReportEmail.fromJson(
              map['reportEmail'] ?? map['report_email'],
            )
          : null,
      onTheWaySent:
          _parseBool(map['onTheWaySent'] ?? map['on_the_way_sent']) ?? false,
      nextStop: (map['nextStop'] ?? map['next_stop']) != null
          ? CompleteVisitNextStop.fromJson(
              map['nextStop'] ?? map['next_stop'],
            )
          : null,
    );
  }
}

class CompleteVisitResModel {
  final bool? success;
  final String? message;
  final String? errorCode;
  final Map<String, dynamic>? errorDetails;
  final CompleteVisitData? data;

  const CompleteVisitResModel({
    this.success,
    this.message,
    this.errorCode,
    this.errorDetails,
    this.data,
  });

  factory CompleteVisitResModel.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const CompleteVisitResModel();
    final errorMap = _asMap(map['error']);
    return CompleteVisitResModel(
      success: _parseBool(map['success']),
      message: (map['message'] ?? errorMap?['message'])?.toString(),
      errorCode: (errorMap?['code'] ?? map['code'])?.toString(),
      errorDetails: _asMap(errorMap?['details']),
      data: map['data'] != null ? CompleteVisitData.fromJson(map['data']) : null,
    );
  }
}

class VisitReportEmailSendData {
  final String? id;
  final String? templateKey;
  final String? templateName;
  final String? kind;
  final String? status;
  final String? skipReason;
  final String? error;
  final String? provider;
  final String? from;
  final String? replyTo;
  final List<String> to;
  final List<String> cc;
  final List<String> bcc;
  final String? subject;
  final String? visitId;
  final String? resendOf;
  final String? createdAt;
  final String? message;

  const VisitReportEmailSendData({
    this.id,
    this.templateKey,
    this.templateName,
    this.kind,
    this.status,
    this.skipReason,
    this.error,
    this.provider,
    this.from,
    this.replyTo,
    this.to = const [],
    this.cc = const [],
    this.bcc = const [],
    this.subject,
    this.visitId,
    this.resendOf,
    this.createdAt,
    this.message,
  });

  static List<String> _parseStringList(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .map((e) => e?.toString().trim() ?? '')
        .where((e) => e.isNotEmpty)
        .toList();
  }

  factory VisitReportEmailSendData.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const VisitReportEmailSendData();
    return VisitReportEmailSendData(
      id: map['id']?.toString(),
      templateKey: (map['templateKey'] ?? map['template_key'])?.toString(),
      templateName: (map['templateName'] ?? map['template_name'])?.toString(),
      kind: map['kind']?.toString(),
      status: map['status']?.toString(),
      skipReason: (map['skipReason'] ?? map['skip_reason'])?.toString(),
      error: map['error']?.toString(),
      provider: map['provider']?.toString(),
      from: map['from']?.toString(),
      replyTo: (map['replyTo'] ?? map['reply_to'])?.toString(),
      to: _parseStringList(map['to']),
      cc: _parseStringList(map['cc']),
      bcc: _parseStringList(map['bcc']),
      subject: map['subject']?.toString(),
      visitId: (map['visitId'] ?? map['visit_id'])?.toString(),
      resendOf: (map['resendOf'] ?? map['resend_of'])?.toString(),
      createdAt: (map['createdAt'] ?? map['created_at'])?.toString(),
      message: map['message']?.toString(),
    );
  }
}

class VisitReportEmailSendResModel {
  final bool? success;
  final String? message;
  final String? errorCode;
  final Map<String, dynamic>? errorDetails;
  final VisitReportEmailSendData? data;

  const VisitReportEmailSendResModel({
    this.success,
    this.message,
    this.errorCode,
    this.errorDetails,
    this.data,
  });

  factory VisitReportEmailSendResModel.fromJson(dynamic raw) {
    final map = _asMap(raw);
    if (map == null) return const VisitReportEmailSendResModel();
    final errorMap = _asMap(map['error']);
    return VisitReportEmailSendResModel(
      success: _parseBool(map['success']),
      message: (map['message'] ?? errorMap?['message'])?.toString(),
      errorCode: (errorMap?['code'] ?? map['code'])?.toString(),
      errorDetails: _asMap(errorMap?['details']),
      data: map['data'] != null
          ? VisitReportEmailSendData.fromJson(map['data'])
          : null,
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
