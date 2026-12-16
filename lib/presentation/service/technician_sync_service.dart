import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_sync_status_model.dart';
import 'package:flutter_skeleton/presentation/screen/technician/today_route/services/equipment_check_sync_service.dart';
import 'package:flutter_skeleton/presentation/screen/technician/today_route/services/visit_media_upload_service.dart';
import 'package:get_it/get_it.dart';
import 'package:package_info_plus/package_info_plus.dart';

class TechnicianLocalQueueCounts {
  final int jobs;
  final int photos;
  final int items;

  const TechnicianLocalQueueCounts({
    required this.jobs,
    required this.photos,
    required this.items,
  });

  int get total => jobs + photos + items;
  bool get isEmpty => total == 0;
}

class TechnicianSyncFlushOutcome {
  final List<String> rejectedMessages;
  final List<String> retryMessages;
  final TechnicianLocalQueueCounts remainingCounts;
  final String? serverTimestamp;

  const TechnicianSyncFlushOutcome({
    this.rejectedMessages = const [],
    this.retryMessages = const [],
    required this.remainingCounts,
    this.serverTimestamp,
  });

  bool get allCleared => remainingCounts.isEmpty;
}

/// Shared coordinator for T27 (Sync status) and T35 (End of day) offline flushing
/// and device registration.
class TechnicianSyncService {
  TechnicianSyncService._();

  static final TechnicianSyncService instance = TechnicianSyncService._();
  static const int _maxFlushBatchSize = 500;

  TechnicianLocalQueueCounts getLocalQueueCounts() {
    final storage = GetIt.I.get<StorageService>();
    final jobs = storage.offlineSyncQueue.length;
    final photos = VisitMediaUploadService.instance.getAllPendingItems().length;
    final items = storage.pendingEquipmentChecks.length;
    return TechnicianLocalQueueCounts(
      jobs: jobs,
      photos: photos,
      items: items,
    );
  }

  Future<bool> hasNetworkConnection() async {
    final results = await Connectivity().checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }

  Future<TechnicianRegisterDeviceResModel> registerCurrentDevice({
    required bool isPrimaryForRoute,
    String? pushToken,
    String? idempotencyKey,
  }) async {
    final storage = GetIt.I.get<StorageService>();
    final interactor = GetIt.I.get<Interactor>();
    String appVersion = '1.0.0';
    try {
      final info = await PackageInfo.fromPlatform();
      if (info.version.trim().isNotEmpty) {
        appVersion = info.version.trim();
      }
    } catch (_) {}

    final platform = Platform.isIOS ? 'ios' : 'android';
    final deviceModel = Platform.isIOS ? 'iPhone' : 'Android Device';

    return interactor.registerTechnicianDevice(
      deviceId: storage.techDeviceId,
      platform: platform,
      deviceModel: deviceModel,
      appVersion: appVersion,
      pushToken: pushToken,
      isPrimaryForRoute: isPrimaryForRoute,
      idempotencyKey: idempotencyKey,
    );
  }

  /// Flushes pending media first (photos/videos via T11 + equipment checks),
  /// then sends queued visit_start / visit actions oldest-first to POST /sync/flush.
  Future<TechnicianSyncFlushOutcome> syncNow({
    String? idempotencyKey,
  }) async {
    final online = await hasNetworkConnection();
    if (!online) {
      throw const HttpException('Internet not connected');
    }

    // 1. Photos/media first so visit reports include them.
    await VisitMediaUploadService.instance.flushPendingMedia();
    await EquipmentCheckSyncService.instance.flushPendingChecks();

    final storage = GetIt.I.get<StorageService>();
    final interactor = GetIt.I.get<Interactor>();

    // Normalize persisted offlineSyncQueue items once so retries keep identical clientUuids.
    final rawQueue = storage.offlineSyncQueue;
    final normalizedQueue = <Map<String, dynamic>>[];
    var queueMutated = false;
    for (final raw in rawQueue) {
      final item = Map<String, dynamic>.from(raw);
      final existingClientUuid = item['clientUuid']?.toString().trim() ?? '';
      final existingIdem = item['idempotencyKey']?.toString().trim() ?? '';
      if (existingClientUuid.isEmpty) {
        item['clientUuid'] = existingIdem.isNotEmpty
            ? existingIdem
            : ApiService.generateUuidV4();
        queueMutated = true;
      }
      normalizedQueue.add(item);
    }
    if (queueMutated) {
      storage.replaceOfflineSyncQueue(normalizedQueue);
    }

    // Build payload items oldest-first (up to 500 per call).
    final batchSource = normalizedQueue.take(_maxFlushBatchSize).toList();
    final startUuidByVisitId = <String, String>{};
    final batchItems = <Map<String, dynamic>>[];

    for (final item in batchSource) {
      final clientUuid = item['clientUuid'].toString();
      final rawEntity =
          (item['entityType'] ?? item['type'] ?? '').toString().trim();
      final isVisitStart = rawEntity == 'visit_start';
      final entityType = isVisitStart ? 'visit_start' : 'visit';
      final visitId = item['visitId']?.toString().trim() ?? '';

      if (isVisitStart && visitId.isNotEmpty) {
        startUuidByVisitId.putIfAbsent(visitId, () => clientUuid);
      }

      final rawPayload = item['payload'] is Map
          ? Map<String, dynamic>.from(item['payload'] as Map)
          : (item['body'] is Map
              ? Map<String, dynamic>.from(item['body'] as Map)
              : <String, dynamic>{});
      if (visitId.isNotEmpty &&
          (rawPayload['visitId']?.toString().trim().isEmpty ?? true)) {
        rawPayload['visitId'] = visitId;
      }

      final capturedAt = (item['capturedAt'] ??
                  item['queuedAt'] ??
                  DateTime.now().toUtc().toIso8601String())
              .toString()
              .trim();

      final dependsOn = (!isVisitStart && visitId.isNotEmpty)
          ? (item['dependsOnClientUuid']?.toString().trim().isNotEmpty == true
              ? item['dependsOnClientUuid'].toString().trim()
              : startUuidByVisitId[visitId])
          : item['dependsOnClientUuid']?.toString().trim();

      batchItems.add(<String, dynamic>{
        'clientUuid': clientUuid,
        'entityType': entityType,
        'changeType':
            (item['changeType']?.toString().trim().isNotEmpty ?? false)
                ? item['changeType'].toString().trim()
                : 'create',
        'payload': rawPayload,
        'capturedAt': capturedAt,
        if (dependsOn != null && dependsOn.isNotEmpty)
          'dependsOnClientUuid': dependsOn,
      });
    }

    final remainingJobsAfterBatch =
        normalizedQueue.length - batchSource.length;
    final remainingMedia =
        VisitMediaUploadService.instance.getAllPendingItems().length;
    final remainingEquipment = storage.pendingEquipmentChecks.length;
    final queueRemaining =
        remainingJobsAfterBatch + remainingMedia + remainingEquipment;

    final flushRes = await interactor.flushTechnicianSyncQueue(
      deviceId: storage.techDeviceId,
      cursor: storage.syncCursor,
      queueRemaining: queueRemaining,
      items: batchItems,
      idempotencyKey: idempotencyKey,
    );

    final flushData = flushRes.data;
    if (flushData != null) {
      if ((flushData.cursor ?? '').trim().isNotEmpty) {
        storage.syncCursor = flushData.parsedCursor;
      }
    }

    final toRemove = <String>{};
    final rejectedMessages = <String>[];
    final retryMessages = <String>[];
    final results = flushData?.parsedResults ?? const [];

    for (final result in results) {
      final uuid = result.clientUuid?.trim() ?? '';
      if (result.isSynced) {
        if (uuid.isNotEmpty) toRemove.add(uuid);
      } else if (result.isRejected) {
        if (uuid.isNotEmpty) toRemove.add(uuid);
        final msg = result.errorMessage?.trim();
        rejectedMessages.add(
          (msg != null && msg.isNotEmpty)
              ? msg
              : 'A queued item was rejected by the server.',
        );
      } else {
        final msg = result.errorMessage?.trim();
        final status = result.status?.trim() ?? 'pending';
        retryMessages.add(
          (msg != null && msg.isNotEmpty)
              ? msg
              : 'Item requires retry ($status).',
        );
      }
    }

    // If the backend returned success with empty results on a flushed batch,
    // only remove if results were absent; if results were returned per-item, remove only processed ones.
    if (toRemove.isNotEmpty) {
      storage.removeOfflineSyncItems(toRemove);
    } else if (results.isEmpty && batchItems.isNotEmpty) {
      // Fallback if server omits per-item results on 200/207 when all applied
      final batchUuids =
          batchItems.map((e) => e['clientUuid'].toString()).toSet();
      storage.removeOfflineSyncItems(batchUuids);
    }

    return TechnicianSyncFlushOutcome(
      rejectedMessages: rejectedMessages,
      retryMessages: retryMessages,
      remainingCounts: getLocalQueueCounts(),
      serverTimestamp: flushData?.serverTimestamp,
    );
  }
}
