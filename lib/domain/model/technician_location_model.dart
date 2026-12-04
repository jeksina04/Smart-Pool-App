class TechnicianLocationResModel {
  bool? success;
  TechnicianLocationData? data;
  String? message;
  String? error;

  TechnicianLocationResModel({
    this.success,
    this.data,
    this.message,
    this.error,
  });

  TechnicianLocationResModel.fromJson(Map<String, dynamic> json) {
    success = _toBool(json['success']);
    data = json['data'] is Map<String, dynamic>
        ? TechnicianLocationData.fromJson(json['data'] as Map<String, dynamic>)
        : null;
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
}

class TechnicianLocationData {
  bool? stored;
  int? nextInSeconds;

  TechnicianLocationData({
    this.stored,
    this.nextInSeconds,
  });

  TechnicianLocationData.fromJson(Map<String, dynamic> json) {
    stored = TechnicianLocationResModel._toBool(json['stored']);
    nextInSeconds = _toInt(json['nextInSeconds'] ?? json['next_in_seconds']);
  }

  static int? _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}
