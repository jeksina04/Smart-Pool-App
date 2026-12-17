class LogoutResModel {
  final bool? success;
  final String? message;
  final LogoutData? data;

  LogoutResModel({
    this.success,
    this.message,
    this.data,
  });

  factory LogoutResModel.fromJson(dynamic json) {
    final map = json is Map<String, dynamic>
        ? json
        : (json is Map ? Map<String, dynamic>.from(json) : null);
    if (map == null) return LogoutResModel();
    return LogoutResModel(
      success: map['success'] as bool?,
      message: map['message']?.toString(),
      data: map['data'] != null ? LogoutData.fromJson(map['data']) : null,
    );
  }
}

class LogoutData {
  final String? message;
  final bool? loggedOut;
  final String? nextStep;
  final String? destinationDescription;

  LogoutData({
    this.message,
    this.loggedOut,
    this.nextStep,
    this.destinationDescription,
  });

  factory LogoutData.fromJson(dynamic json) {
    final map = json is Map<String, dynamic>
        ? json
        : (json is Map ? Map<String, dynamic>.from(json) : null);
    if (map == null) return LogoutData();
    return LogoutData(
      message: map['message']?.toString(),
      loggedOut: map['loggedOut'] as bool?,
      nextStep: map['nextStep']?.toString(),
      destinationDescription: map['destinationDescription']?.toString(),
    );
  }
}
