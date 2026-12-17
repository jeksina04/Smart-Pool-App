class TechnicianOnMyWayResModel {
  bool? success;
  TechnicianOnMyWayData? data;
  String? message;
  String? error;

  TechnicianOnMyWayResModel({
    this.success,
    this.data,
    this.message,
    this.error,
  });

  TechnicianOnMyWayResModel.fromJson(Map<String, dynamic> json) {
    success = _toBool(json['success']);
    data = json['data'] is Map<String, dynamic>
        ? TechnicianOnMyWayData.fromJson(json['data'] as Map<String, dynamic>)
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

class TechnicianOnMyWayData {
  bool? sent;
  bool? vehicleIncluded;
  Map<String, dynamic>? delivery;

  TechnicianOnMyWayData({
    this.sent,
    this.vehicleIncluded,
    this.delivery,
  });

  TechnicianOnMyWayData.fromJson(Map<String, dynamic> json) {
    sent = TechnicianOnMyWayResModel._toBool(json['sent']);
    vehicleIncluded = TechnicianOnMyWayResModel._toBool(
      json['vehicleIncluded'] ?? json['vehicle_included'],
    );
    delivery = json['delivery'] is Map<String, dynamic>
        ? json['delivery'] as Map<String, dynamic>
        : null;
  }
}
