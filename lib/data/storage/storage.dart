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
import '../../domain/model/technician_pool_equipment_model.dart';
import '../../domain/model/technician_visit_detail_model.dart';
import '../../domain/model/technician_visit_tools_model.dart';

class TechnicianVisitSession {
  TechnicianVisitDetailData? visitDetail;
  String? etag;
  final Map<String, double> readingValues = <String, double>{};
  TechnicianWaterLsiData? lsiResult;
  List<Map<String, dynamic>> chemicalsUsed = <Map<String, dynamic>>[];
  final Map<String, String> checklistPhotoMediaIds = <String, String>{};
  String? signatureStorageKey;
  String? signatureName;
  bool signatureSkipped = false;
  int? uploadedPhotoCount;
  String? completionNote;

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

  Map<String, dynamic>? toSignaturePayload() {
    final key = signatureStorageKey?.trim() ?? '';
    if (key.isEmpty || signatureSkipped) return null;
    final name = signatureName?.trim() ?? '';
    return <String, dynamic>{
      'storageKey': key,
      if (name.isNotEmpty) 'name': name,
    };
  }
}

class StorageService {
  final _box = Hive.box(box);
  final Map<String, TechnicianVisitSession> _visitSessions =
      <String, TechnicianVisitSession>{};
  final ValueNotifier<int> technicianProfileVersion = ValueNotifier<int>(0);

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

  // --- Customer App Storage Properties (development branch) ---

  String get customerPoolId => _box.get(customerPoolIdKey) ?? "";
  set customerPoolId(String id) => _box.put(customerPoolIdKey, id);

  String get customerCompanyId => _box.get(customerCompanyIdKey) ?? "";
  set customerCompanyId(String id) => _box.put(customerCompanyIdKey, id);

  Map<String, String> get unavailableVisits {
    final raw = _box.get(unavailableVisitsKey);
    if (raw == null) return {};
    try {
      return Map<String, String>.from(json.decode(raw));
    } catch (_) {
      return {};
    }
  }

  set unavailableVisits(Map<String, String> map) {
    _box.put(unavailableVisitsKey, json.encode(map));
  }

  // --- Technician App Storage Properties (technician_temp branch) ---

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
      final avatar = model.data?.avatarUrl?.trim();
      if (avatar != null && avatar.isNotEmpty) {
        _syncUserInfoAvatar(avatar);
      }
    }
    technicianProfileVersion.value = technicianProfileVersion.value + 1;
  }

  void updateSavedAvatarUrl(String avatarUrl) {
    final trimmed = avatarUrl.trim();
    if (trimmed.isEmpty) return;
    final current = technicianProfile;
    technicianProfile = TechnicianProfileResModel(
      success: current?.success ?? true,
      message: current?.message,
      data: (current?.data ?? TechnicianProfileData()).copyWith(
        avatarUrl: trimmed,
      ),
    );
  }

  void _syncUserInfoAvatar(String avatarUrl) {
    final currentUser = userInfo;
    final data = currentUser?.data;
    final person = data?.person;
    if (currentUser == null || data == null || person == null) return;
    if (person.avatarUrl?.trim() == avatarUrl) return;
    userInfo = LoginResModel(
      success: currentUser.success,
      message: currentUser.message,
      data: LoginData(
        message: data.message,
        welcomeHeader: data.welcomeHeader,
        welcomeSubheader: data.welcomeSubheader,
        role: data.role,
        homeScreen: data.homeScreen,
        destinationDescription: data.destinationDescription,
        termsAccepted: data.termsAccepted,
        uiNotice: data.uiNotice,
        accessToken: data.accessToken,
        refreshToken: data.refreshToken,
        deviceId: data.deviceId,
        techDeviceId: data.techDeviceId,
        person: PersonModel(
          id: person.id,
          firstName: person.firstName,
          lastName: person.lastName,
          email: person.email,
          phone: person.phone,
          avatarUrl: avatarUrl,
        ),
        company: data.company,
      ),
    );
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

  List<EquipmentTypeOptionModel> get equipmentTypes {
    final raw = _box.get(technicianEquipmentTypesKey);
    if (raw is! String || raw.isEmpty) return const [];
    try {
      final decoded = json.decode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => EquipmentTypeOptionModel.fromJson(
            Map<String, dynamic>.from(e)))
            .where((e) => e.displayLabel.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  set equipmentTypes(List<EquipmentTypeOptionModel> types) {
    if (types.isEmpty) {
      _box.delete(technicianEquipmentTypesKey);
    } else {
      _box.put(
        technicianEquipmentTypesKey,
        json.encode(types.map((e) => e.toJson()).toList()),
      );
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

  // --- Technician Visit Session & ETag Management ---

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
      final previous = session.visitDetail;
      if (previous != null) {
        if ((data.readings?.isEmpty ?? true) &&
            (previous.readings?.isNotEmpty ?? false)) {
          data.readings = previous.readings;
        }
        data.stop ??= previous.stop;
        data.customer ??= previous.customer;
        data.address ??= previous.address;
        data.access ??= previous.access;
        data.pool ??= previous.pool;
        data.poolId ??= previous.poolId;
        data.healthScore ??= previous.healthScore;
        data.counts ??= previous.counts;
        if ((data.checklist?.items?.isEmpty ?? true) &&
            (previous.checklist?.items?.isNotEmpty ?? false)) {
          data.checklist = previous.checklist;
        }
        data.customerNotes ??= previous.customerNotes;
        data.officeNotes ??= previous.officeNotes;
        data.signature ??= previous.signature;
        data.charges ??= previous.charges;
      }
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

  void saveVisitSignatureSession(
      String visitId, {
        String? storageKey,
        String? name,
        required bool skipped,
      }) {
    final id = visitId.trim();
    if (id.isEmpty) return;
    final session = getOrCreateVisitSession(id);
    final cleanKey = storageKey?.trim();
    final cleanName = name?.trim();
    session.signatureSkipped = skipped;
    if (skipped) {
      session.signatureStorageKey = null;
      session.signatureName = null;
    } else {
      session.signatureStorageKey =
      (cleanKey != null && cleanKey.isNotEmpty) ? cleanKey : null;
      session.signatureName =
      (cleanName != null && cleanName.isNotEmpty) ? cleanName : null;
    }
  }

  // --- Offline Queues & Pending Media ---

  int get syncCursor {
    final val = _box.get(syncCursorKey);
    if (val is int) return val;
    if (val is String) return int.tryParse(val) ?? 0;
    return 0;
  }

  set syncCursor(int value) {
    _box.put(syncCursorKey, value);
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
    final normalized = Map<String, dynamic>.from(item);
    final existingClientUuid = normalized['clientUuid']?.toString().trim() ?? '';
    final existingIdemKey =
        normalized['idempotencyKey']?.toString().trim() ?? '';
    if (existingClientUuid.isEmpty && existingIdemKey.isNotEmpty) {
      normalized['clientUuid'] = existingIdemKey;
    } else if (existingClientUuid.isEmpty) {
      normalized['clientUuid'] = ApiService.generateUuidV4();
    }
    final clientUuid = normalized['clientUuid']?.toString() ?? '';
    final key = normalized['idempotencyKey']?.toString();
    if ((key != null &&
            key.isNotEmpty &&
            current.any((e) => e['idempotencyKey']?.toString() == key)) ||
        (clientUuid.isNotEmpty &&
            current.any((e) => e['clientUuid']?.toString() == clientUuid))) {
      return;
    }
    current.add(normalized);
    _box.put(offlineSyncQueueKey, json.encode(current));
  }

  void removeOfflineSyncItems(Set<String> clientUuids) {
    if (clientUuids.isEmpty) return;
    final current = List<Map<String, dynamic>>.from(offlineSyncQueue);
    current.removeWhere((e) {
      final cu = e['clientUuid']?.toString().trim() ?? '';
      final ik = e['idempotencyKey']?.toString().trim() ?? '';
      return (cu.isNotEmpty && clientUuids.contains(cu)) ||
          (ik.isNotEmpty && clientUuids.contains(ik));
    });
    if (current.isEmpty) {
      _box.delete(offlineSyncQueueKey);
    } else {
      _box.put(offlineSyncQueueKey, json.encode(current));
    }
  }

  void replaceOfflineSyncQueue(List<Map<String, dynamic>> items) {
    if (items.isEmpty) {
      _box.delete(offlineSyncQueueKey);
    } else {
      _box.put(offlineSyncQueueKey, json.encode(items));
    }
  }

  void clearOfflineSyncQueue() {
    _box.delete(offlineSyncQueueKey);
  }

  List<Map<String, dynamic>> get pendingEquipmentChecks {
    final raw = _box.get(pendingEquipmentChecksKey);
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

  void enqueuePendingEquipmentCheck(Map<String, dynamic> checkItem) {
    final current = List<Map<String, dynamic>>.from(pendingEquipmentChecks);
    final key = checkItem['idempotencyKey']?.toString();
    if (key != null &&
        key.isNotEmpty &&
        current.any((e) => e['idempotencyKey']?.toString() == key)) {
      return;
    }
    current.add(checkItem);
    _box.put(pendingEquipmentChecksKey, json.encode(current));
  }

  void updatePendingEquipmentCheckPhotoKey(
      String idempotencyKey,
      String storageKey,
      ) {
    final current = List<Map<String, dynamic>>.from(pendingEquipmentChecks);
    var changed = false;
    for (final item in current) {
      if (item['idempotencyKey']?.toString() == idempotencyKey) {
        item['uploadedPhotoKey'] = storageKey;
        changed = true;
      }
    }
    if (changed) {
      _box.put(pendingEquipmentChecksKey, json.encode(current));
    }
  }

  void removePendingEquipmentCheck(String idempotencyKey) {
    final current = List<Map<String, dynamic>>.from(pendingEquipmentChecks);
    current.removeWhere(
          (e) => e['idempotencyKey']?.toString() == idempotencyKey,
    );
    if (current.isEmpty) {
      _box.delete(pendingEquipmentChecksKey);
    } else {
      _box.put(pendingEquipmentChecksKey, json.encode(current));
    }
  }

  bool get mediaWifiOnly => _box.get(mediaWifiOnlyKey) as bool? ?? false;

  set mediaWifiOnly(bool value) {
    _box.put(mediaWifiOnlyKey, value);
  }

  List<Map<String, dynamic>> get pendingVisitMedia {
    final raw = _box.get(pendingVisitMediaKey);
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

  List<Map<String, dynamic>> getPendingVisitMediaForVisit(String visitId) {
    final target = visitId.trim();
    if (target.isEmpty) return const [];
    return pendingVisitMedia
        .where((e) => e['visitId']?.toString().trim() == target)
        .toList();
  }

  void upsertPendingVisitMedia(Map<String, dynamic> mediaItem) {
    final clientUuid = mediaItem['clientUuid']?.toString().trim() ?? '';
    if (clientUuid.isEmpty) return;
    final current = List<Map<String, dynamic>>.from(pendingVisitMedia);
    final idx = current.indexWhere(
          (e) => e['clientUuid']?.toString().trim() == clientUuid,
    );
    if (idx >= 0) {
      current[idx] = Map<String, dynamic>.from(mediaItem);
    } else {
      current.add(Map<String, dynamic>.from(mediaItem));
    }
    _box.put(pendingVisitMediaKey, json.encode(current));
  }

  void removePendingVisitMedia(String clientUuid) {
    final target = clientUuid.trim();
    if (target.isEmpty) return;
    final current = List<Map<String, dynamic>>.from(pendingVisitMedia);
    current.removeWhere(
          (e) => e['clientUuid']?.toString().trim() == target,
    );
    if (current.isEmpty) {
      _box.delete(pendingVisitMediaKey);
    } else {
      _box.put(pendingVisitMediaKey, json.encode(current));
    }
  }

  // --- Reset & Cleanup ---

  List<Map<String, dynamic>> getWorkOrderSelectedParts(String workOrderId) {
    final target = workOrderId.trim();
    if (target.isEmpty) return const [];
    final raw = _box.get(workOrderSelectedPartsKey);
    if (raw is! String || raw.isEmpty) return const [];
    try {
      final decoded = json.decode(raw);
      if (decoded is Map && decoded[target] is List) {
        return (decoded[target] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  void saveWorkOrderSelectedParts(
    String workOrderId,
    List<Map<String, dynamic>> items,
  ) {
    final target = workOrderId.trim();
    if (target.isEmpty) return;
    Map<String, dynamic> map = <String, dynamic>{};
    final raw = _box.get(workOrderSelectedPartsKey);
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = json.decode(raw);
        if (decoded is Map) {
          map = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }
    if (items.isEmpty) {
      map.remove(target);
    } else {
      map[target] = items;
    }
    if (map.isEmpty) {
      _box.delete(workOrderSelectedPartsKey);
    } else {
      _box.put(workOrderSelectedPartsKey, json.encode(map));
    }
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
