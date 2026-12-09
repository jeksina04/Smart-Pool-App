import 'dart:convert';

class TechnicianRolesResModel {
  final bool? success;
  final String? message;
  final TechnicianRolesData? data;

  TechnicianRolesResModel({
    this.success,
    this.message,
    this.data,
  });

  factory TechnicianRolesResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianRolesResModel();
    return TechnicianRolesResModel(
      success: _parseBool(map['success']),
      message: map['message']?.toString(),
      data: map['data'] != null
          ? TechnicianRolesData.fromJson(map['data'])
          : (map.containsKey('roles')
              ? TechnicianRolesData.fromJson(map)
              : null),
    );
  }
}

class TechnicianRolesData {
  final TechnicianRoleSummary? myRole;
  final List<TechnicianRoleItem> roles;
  final String? note;

  TechnicianRolesData({
    this.myRole,
    this.roles = const [],
    this.note,
  });

  factory TechnicianRolesData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return TechnicianRolesData();

    final rawRoles = map['roles'];
    final roles = rawRoles is List
        ? rawRoles.map(TechnicianRoleItem.fromJson).toList()
        : const <TechnicianRoleItem>[];

    final rawNote = map['note']?.toString().trim();

    return TechnicianRolesData(
      myRole: (map['myRole'] ?? map['my_role']) != null
          ? TechnicianRoleSummary.fromJson(map['myRole'] ?? map['my_role'])
          : null,
      roles: roles,
      note: (rawNote != null && rawNote.isNotEmpty) ? rawNote : null,
    );
  }

  int initialRoleIndex() {
    if (roles.isEmpty) return 0;
    for (var i = 0; i < roles.length; i++) {
      if (roles[i].isMine) return i;
    }
    final myKey = myRole?.key?.trim().toLowerCase();
    if (myKey != null && myKey.isNotEmpty) {
      for (var i = 0; i < roles.length; i++) {
        if (roles[i].key?.trim().toLowerCase() == myKey) return i;
      }
    }
    return 0;
  }
}

class TechnicianRoleSummary {
  final String? key;
  final String? label;

  const TechnicianRoleSummary({this.key, this.label});

  factory TechnicianRoleSummary.fromJson(dynamic json) {
    if (json is String) {
      return TechnicianRoleSummary(key: json, label: json);
    }
    final map = _asMap(json);
    if (map == null) return const TechnicianRoleSummary();
    return TechnicianRoleSummary(
      key: map['key']?.toString(),
      label: map['label']?.toString(),
    );
  }
}

class TechnicianRoleItem {
  final String? key;
  final String? label;
  final bool isMine;
  final List<RoleCapabilityItem> capabilities;

  const TechnicianRoleItem({
    this.key,
    this.label,
    this.isMine = false,
    this.capabilities = const [],
  });

  factory TechnicianRoleItem.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return const TechnicianRoleItem();

    final rawCaps = map['capabilities'];
    final caps = rawCaps is List
        ? rawCaps.map(RoleCapabilityItem.fromJson).toList()
        : const <RoleCapabilityItem>[];

    return TechnicianRoleItem(
      key: map['key']?.toString(),
      label: map['label']?.toString(),
      isMine: _parseBool(map['isMine'] ?? map['is_mine']) ?? false,
      capabilities: caps,
    );
  }
}

class RoleCapabilityItem {
  final String? key;
  final String? label;
  final bool allowed;

  const RoleCapabilityItem({
    this.key,
    this.label,
    this.allowed = false,
  });

  factory RoleCapabilityItem.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return const RoleCapabilityItem();
    return RoleCapabilityItem(
      key: map['key']?.toString(),
      label: map['label']?.toString(),
      allowed: _parseBool(map['allowed']) ?? false,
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
