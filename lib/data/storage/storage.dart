import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import '../api/api_service.dart';
import 'storage_constants.dart';
import '../../domain/model/login_model.dart';
import '../../domain/model/app_config_model.dart';
import '../../domain/model/technician_profile_model.dart';
import '../../domain/model/technician_today_routes_model.dart';
import '../../domain/model/technician_visit_detail_model.dart';
import '../../domain/model/technician_visit_tools_model.dart';

class TechnicianVisitSession {
  TechnicianVisitDetailData? visitDetail;
  String? etag;
  final Map<String, double> readingValues = <String, double>{};
  TechnicianWaterLsiData? lsiResult;
  List<Map<String, dynamic>> chemicalsUsed = <Map<String, dynamic>>[];
  final Map<String, String> checklistPhotoMediaIds = <String, String>{};

  List<Map<String, dynamic>> toReadingsPayload() {
    return readingValues.entries
        .map(
          (entry) => <String, dynamic>{
            'parameterCode': entry.key,
            'value': entry.value,
          },
        )
        .toList();
  }
}

class StorageService {
  final _box = Hive.box(box);
  final Map<String, TechnicianVisitSession> _visitSessions =
      <String, TechnicianVisitSession>{};

  bool hasData(String key) => _box.containsKey(key);

  String get authToken {
    return _box.get(authTokenKey) ?? "";
  }

  set authToken(String token) {
    _box.put(authTokenKey, token);
    GetIt.I.get<ApiService>().setAuthToken(token);
  }

  String get refreshToken {
    return _box.get(refreshTokenKey) ?? "";
  }

  set refreshToken(String token) {
    _box.put(refreshTokenKey, token);
  }

  Locale get appLocale {
    return Locale(_box.get(appLocaleKey) ?? "en");
  }

  set appLocale(Locale locale) {
    _box.put(appLocaleKey, locale.languageCode);
  }

  LoginResModel? get userInfo {
    final raw = _box.get(userInfoKey);
    if (raw == null) return null;
    try {
      return LoginResModel.fromJson(json.decode(raw));
    } catch (_) {
      return null;
    }
  }

  set userInfo(LoginResModel? loginModel) {
    if (loginModel == null) {
      _box.delete(userInfoKey);
    } else {
      _box.put(userInfoKey, json.encode(loginModel.toJson()));
    }
  }

  AppConfigResModel? get appConfig {
    final raw = _box.get(appConfigKey);
    if (raw == null) return null;
    try {
      return AppConfigResModel.fromJson(json.decode(raw));
    } catch (_) {
      return null;
    }
  }

  set appConfig(AppConfigResModel? config) {
    if (config == null) {
      _box.delete(appConfigKey);
    } else {
      _box.put(appConfigKey, json.encode(config.toJson()));
    }
  }

  String get userRole {
    final role = _box.get(userRoleKey);
    if (role != null && (role as String).isNotEmpty) return role;
    return userInfo?.data?.role ?? "";
  }

  set userRole(String role) {
    _box.put(userRoleKey, role);
  }

  String get techDeviceId {
    final id = _box.get(techDeviceIdKey);
    if (id is String && id.isNotEmpty) return id;

    final userDeviceId =
        userInfo?.data?.techDeviceId ?? userInfo?.data?.deviceId;
    if (userDeviceId != null && userDeviceId.isNotEmpty) {
      _box.put(techDeviceIdKey, userDeviceId);
      return userDeviceId;
    }

    final prefix = Platform.isIOS ? 'ios' : 'android';
    final generated = '$prefix-${ApiService.generateUuidV4()}';
    _box.put(techDeviceIdKey, generated);
    return generated;
  }

  set techDeviceId(String id) {
    _box.put(techDeviceIdKey, id);
  }

  TechnicianTodayRoutesResModel? get todayRoutes {
    final raw = _box.get(todayRoutesKey);
    if (raw == null) return null;
    try {
      return TechnicianTodayRoutesResModel.fromJson(json.decode(raw));
    } catch (_) {
      return null;
    }
  }

  set todayRoutes(TechnicianTodayRoutesResModel? model) {
    if (model == null) {
      _box.delete(todayRoutesKey);
    } else {
      _box.put(todayRoutesKey, json.encode(model.toJson()));
    }
  }

  TechnicianProfileResModel? get technicianProfile {
    final raw = _box.get(technicianProfileKey);
    if (raw == null) return null;
    try {
      return TechnicianProfileResModel.fromJson(json.decode(raw));
    } catch (_) {
      return null;
    }
  }

  set technicianProfile(TechnicianProfileResModel? model) {
    if (model == null) {
      _box.delete(technicianProfileKey);
    } else {
      _box.put(technicianProfileKey, json.encode(model.toJson()));
    }
  }

  List<String> get workTypes {
    final raw = _box.get(technicianWorkTypesKey);
    if (raw is! String || raw.isEmpty) return const [];
    try {
      final decoded = json.decode(raw);
      if (decoded is List) {
        return decoded
            .map((e) => e?.toString().trim() ?? '')
            .where((e) => e.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  set workTypes(List<String> types) {
    if (types.isEmpty) {
      _box.delete(technicianWorkTypesKey);
    } else {
      _box.put(technicianWorkTypesKey, json.encode(types));
    }
  }

  int? get cachedPublishVersion {
    return _box.get(cachedPublishVersionKey) as int?;
  }

  set cachedPublishVersion(int? version) {
    if (version == null) {
      _box.delete(cachedPublishVersionKey);
    } else {
      _box.put(cachedPublishVersionKey, version);
    }
  }

  bool get isRouteUpdated {
    return _box.get(routeUpdatedFlagKey) ?? false;
  }

  set isRouteUpdated(bool updated) {
    _box.put(routeUpdatedFlagKey, updated);
  }

  String? getVisitEtag(String visitId) {
    final sessionEtag = _visitSessions[visitId]?.etag;
    if (sessionEtag != null && sessionEtag.isNotEmpty) return sessionEtag;
    final val = _box.get('visitEtag_$visitId');
    return val is String && val.isNotEmpty ? val : null;
  }

  void setVisitEtag(String visitId, String? etag) {
    if (etag == null || etag.isEmpty) return;
    _visitSessions[visitId]?.etag = etag;
    _box.put('visitEtag_$visitId', etag);
  }

  TechnicianVisitSession? getVisitSession(String visitId) {
    final id = visitId.trim();
    if (id.isEmpty) return null;
    return _visitSessions[id];
  }

  TechnicianVisitSession getOrCreateVisitSession(String visitId) {
    final id = visitId.trim();
    return _visitSessions.putIfAbsent(id, TechnicianVisitSession.new);
  }

  TechnicianVisitSession saveVisitDetailSession(
    String visitId,
    TechnicianVisitDetailData? data, {
    String? etag,
  }) {
    final id = visitId.trim();
    final session = getOrCreateVisitSession(id);
    if (data != null) {
      session.visitDetail = data;
      for (final reading in data.readings ?? const <VisitReadingModel>[]) {
        final code = reading.code?.trim();
        final serverVal = reading.value?.toDouble();
        if (code != null &&
            code.isNotEmpty &&
            serverVal != null &&
            !session.readingValues.containsKey(code)) {
          session.readingValues[code] = serverVal;
        }
      }
      for (final item in data.checklist?.items ?? const <VisitChecklistItemModel>[]) {
        final itemId = item.id?.trim();
        final mediaId = item.mediaId?.trim();
        if (itemId != null &&
            itemId.isNotEmpty &&
            mediaId != null &&
            mediaId.isNotEmpty) {
          session.checklistPhotoMediaIds[itemId] = mediaId;
        }
      }
    }
    final resolvedEtag = (etag != null && etag.trim().isNotEmpty)
        ? etag.trim()
        : data?.etag?.trim();
    if (resolvedEtag != null && resolvedEtag.isNotEmpty) {
      session.etag = resolvedEtag;
      setVisitEtag(id, resolvedEtag);
    }
    return session;
  }

  void updateVisitStartSession(
    String visitId, {
    String? status,
    String? arrivedAt,
    String? etag,
  }) {
    final id = visitId.trim();
    if (id.isEmpty) return;
    final session = getOrCreateVisitSession(id);
    final detail = session.visitDetail;
    if (detail != null) {
      if (status != null && status.isNotEmpty) {
        detail.status = status;
        detail.stop?.status = status;
      }
      if (arrivedAt != null && arrivedAt.isNotEmpty) {
        detail.arrivedAt = arrivedAt;
      }
      if (etag != null && etag.isNotEmpty) {
        detail.etag = etag;
      }
    }
    if (etag != null && etag.isNotEmpty) {
      session.etag = etag;
      setVisitEtag(id, etag);
    }
  }

  List<Map<String, dynamic>> get offlineSyncQueue {
    final raw = _box.get(offlineSyncQueueKey);
    if (raw is! String || raw.isEmpty) return const [];
    try {
      final decoded = json.decode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  void enqueueOfflineAction(Map<String, dynamic> item) {
    final current = List<Map<String, dynamic>>.from(offlineSyncQueue);
    final key = item['idempotencyKey']?.toString();
    if (key != null &&
        key.isNotEmpty &&
        current.any((e) => e['idempotencyKey']?.toString() == key)) {
      return;
    }
    current.add(item);
    _box.put(offlineSyncQueueKey, json.encode(current));
  }

  void clearOfflineSyncQueue() {
    _box.delete(offlineSyncQueueKey);
  }

  clear() async {
    final preservedDeviceId = _box.get(techDeviceIdKey);
    _visitSessions.clear();
    try {
      GetIt.I.get<ApiService>().setAuthToken("");
    } catch (_) {}
    await _box.clear();
    if (preservedDeviceId is String && preservedDeviceId.isNotEmpty) {
      await _box.put(techDeviceIdKey, preservedDeviceId);
    }
  }

  remove(String key) async => await _box.delete(key);

/*****listeners*****
    _box.watch(key: "").forEach((element) {});
 *******************/
}
