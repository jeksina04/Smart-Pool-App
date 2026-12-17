import 'dart:convert';

class ResetPasswordReqModel {
  final String? verificationToken;
  final String? phone;
  final String? currentPassword;
  final String newPassword;
  final String confirmPassword;

  ResetPasswordReqModel({
    this.verificationToken,
    this.phone,
    this.currentPassword,
    required this.newPassword,
    required this.confirmPassword,
  });

  Map<String, dynamic> toJson() => {
        if (verificationToken != null) "verificationToken": verificationToken,
        if (phone != null) "phone": phone,
        if (currentPassword != null) "currentPassword": currentPassword,
        "newPassword": newPassword,
        "confirmPassword": confirmPassword,
      };
}

class ResetPasswordResModel {
  final bool? success;
  final String? message;
  final ResetPasswordData? data;

  ResetPasswordResModel({this.success, this.message, this.data});

  factory ResetPasswordResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return ResetPasswordResModel();
    return ResetPasswordResModel(
      success: _parseBool(map['success']),
      message: map['message']?.toString(),
      data: map['data'] != null ? ResetPasswordData.fromJson(map['data']) : null,
    );
  }
}

class ResetPasswordData {
  final String? message;
  final String? status;
  final bool? loggedIn;
  final String? nextStep;

  ResetPasswordData({this.message, this.status, this.loggedIn, this.nextStep});

  factory ResetPasswordData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return ResetPasswordData();
    return ResetPasswordData(
      message: map['message']?.toString(),
      status: map['status']?.toString(),
      loggedIn: _parseBool(map['loggedIn']),
      nextStep: map['nextStep']?.toString(),
    );
  }
}

Map<String, dynamic>? _asMap(dynamic val) {
  if (val is Map<String, dynamic>) return val;
  if (val is Map) return Map<String, dynamic>.from(val);
  if (val is String && val.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(val);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
  }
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