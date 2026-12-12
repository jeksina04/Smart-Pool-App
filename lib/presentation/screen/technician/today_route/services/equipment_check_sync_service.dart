import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_equipment_event_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_equipment_detail_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:get_it/get_it.dart';

/// Coordinates equipment photo upload (POST /uploads -> PUT signed URL) and
/// equipment check event logging (POST /equipment/{id}/events), including
/// offline queueing and automatic replay when connectivity returns.
class EquipmentCheckSyncService {
  EquipmentCheckSyncService._();

  static final EquipmentCheckSyncService instance = EquipmentCheckSyncService._();

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  Completer<Set<String>>? _activeFlush;

  void ensureListening() {
    if (_connectivitySub != null) return;
    _connectivitySub =
        Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      if (results.any((r) => r != ConnectivityResult.none)) {
        flushPendingChecks();
      }
    });
  }

  TechnicianRoutesRepo _createRepo() =>
      TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl());

  Future<TechnicianUploadUrlResModel> _requestUploadUrl({
    required String purpose,
    required String mimeType,
    required String clientUuid,
    String? idempotencyKey,
  }) {
    if (GetIt.I.isRegistered<GetTechnicianUploadUrl>()) {
      return GetIt.I.get<GetTechnicianUploadUrl>()(
        purpose: purpose,
        mimeType: mimeType,
        clientUuid: clientUuid,
        idempotencyKey: idempotencyKey,
      );
    }
    return _createRepo().getTechnicianUploadUrl(
      purpose: purpose,
      mimeType: mimeType,
      clientUuid: clientUuid,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<void> _putToSignedUrl({
    required String uploadUrl,
    required List<int> bytes,
    required Map<String, String> headers,
  }) {
    if (GetIt.I.isRegistered<UploadFileToSignedUrl>()) {
      return GetIt.I.get<UploadFileToSignedUrl>()(
        uploadUrl: uploadUrl,
        bytes: bytes,
        headers: headers,
      );
    }
    return _createRepo().uploadFileToSignedUrl(
      uploadUrl: uploadUrl,
      bytes: bytes,
      headers: headers,
    );
  }

  Future<TechnicianEquipmentEventResModel> postEquipmentEvent({
    required String equipmentId,
    required String type,
    required String condition,
    Map<String, dynamic>? reading,
    String? note,
    String? photoKey,
    String? idempotencyKey,
  }) {
    if (GetIt.I.isRegistered<LogTechnicianEquipmentEvent>()) {
      return GetIt.I.get<LogTechnicianEquipmentEvent>()(
        equipmentId: equipmentId,
        type: type,
        condition: condition,
        reading: reading,
        note: note,
        photoKey: photoKey,
        idempotencyKey: idempotencyKey,
      );
    }
    return _createRepo().logEquipmentEvent(
      equipmentId: equipmentId,
      type: type,
      condition: condition,
      reading: reading,
      note: note,
      photoKey: photoKey,
      idempotencyKey: idempotencyKey,
    );
  }

  static String inferMimeType(String path) {
    final lower = path.trim().toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.heic')) return 'image/heic';
    return 'image/jpeg';
  }

  static bool isOfflineError(Object error) {
    if (error is SocketException) return true;
    if (error is ApiException && error.statusCode != null) return false;
    final msg = error.toString().toLowerCase();
    return msg.contains('internet not connected') ||
        msg.contains('socketexception') ||
        msg.contains('failed host lookup') ||
        msg.contains('network is unreachable') ||
        msg.contains('connection refused') ||
        msg.contains('connection timed out') ||
        msg.contains('connection error');
  }

  Future<String> uploadEquipmentPhoto({
    required String photoPath,
    required String clientUuid,
    String? uploadIdempotencyKey,
  }) async {
    final file = File(photoPath);
    if (!await file.exists()) {
      throw const ApiException(
        'Selected photo file could not be found.',
        statusCode: 422,
        code: 'VALIDATION_ERROR',
        details: <String, dynamic>{'field': 'photoKey'},
      );
    }

    final bytes = await file.readAsBytes();
    final mimeType = inferMimeType(photoPath);

    final urlRes = await _requestUploadUrl(
      purpose: 'equipment_photo',
      mimeType: mimeType,
      clientUuid: clientUuid,
      idempotencyKey: uploadIdempotencyKey,
    );

    final uploadData = urlRes.data;
    final uploadUrl = uploadData?.uploadUrl?.trim() ?? '';
    final storageKey = uploadData?.storageKey?.trim() ?? '';
    final maxBytes = uploadData?.maxBytes;

    if (maxBytes != null && bytes.length > maxBytes) {
      throw ApiException(
        'Photo exceeds max upload size (${(maxBytes / (1024 * 1024)).toStringAsFixed(0)} MB).',
        statusCode: 422,
        code: 'VALIDATION_ERROR',
        details: const <String, dynamic>{'field': 'photoKey'},
      );
    }

    if (uploadUrl.isEmpty || storageKey.isEmpty) {
      throw const ApiException('Unable to prepare equipment photo upload.');
    }

    final headers = Map<String, String>.from(uploadData?.headers ?? const {});
    headers.putIfAbsent('Content-Type', () => mimeType);

    await _putToSignedUrl(
      uploadUrl: uploadUrl,
      bytes: bytes,
      headers: headers,
    );

    return storageKey;
  }

  /// Sends queued offline equipment checks in order: photo upload first, then
  /// POST /equipment/{id}/events. Returns synced equipment IDs.
  Future<bool> flushPendingChecks({String? onlyForEquipmentId}) async {
    final inFlight = _activeFlush;
    if (inFlight != null) {
      final syncedIds = await inFlight.future;
      if (onlyForEquipmentId == null) return syncedIds.isNotEmpty;
      return syncedIds.contains(onlyForEquipmentId.trim());
    }

    final completer = Completer<Set<String>>();
    _activeFlush = completer;
    final syncedIds = <String>{};

    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (!connectivity.any((r) => r != ConnectivityResult.none)) {
        completer.complete(syncedIds);
        return false;
      }

      final storage = GetIt.I.get<StorageService>();
      final queue = List<Map<String, dynamic>>.from(storage.pendingEquipmentChecks);

      for (final item in queue) {
        final idempotencyKey = item['idempotencyKey']?.toString().trim() ?? '';
        final equipmentId = item['equipmentId']?.toString().trim() ?? '';
        final type = item['type']?.toString().trim() ?? '';
        final condition = item['condition']?.toString().trim() ?? '';
        if (idempotencyKey.isEmpty ||
            equipmentId.isEmpty ||
            type.isEmpty ||
            condition.isEmpty) {
          if (idempotencyKey.isNotEmpty) {
            storage.removePendingEquipmentCheck(idempotencyKey);
          }
          continue;
        }

        try {
          var photoKey = item['uploadedPhotoKey']?.toString().trim();
          final photoPath = item['photoPath']?.toString().trim();
          if ((photoKey == null || photoKey.isEmpty) &&
              photoPath != null &&
              photoPath.isNotEmpty) {
            final photoFile = File(photoPath);
            if (await photoFile.exists()) {
              final clientUuid =
                  item['photoClientUuid']?.toString().trim().isNotEmpty == true
                      ? item['photoClientUuid'].toString().trim()
                      : ApiService.generateUuidV4();
              final uploadIdempotencyKey =
                  item['photoUploadIdempotencyKey']?.toString().trim();
              photoKey = await uploadEquipmentPhoto(
                photoPath: photoPath,
                clientUuid: clientUuid,
                uploadIdempotencyKey: uploadIdempotencyKey,
              );
              storage.updatePendingEquipmentCheckPhotoKey(
                idempotencyKey,
                photoKey,
              );
            }
          }

          final rawReading = item['reading'];
          final Map<String, dynamic>? reading = rawReading is Map
              ? Map<String, dynamic>.from(rawReading)
              : null;
          final note = item['note']?.toString();

          await postEquipmentEvent(
            equipmentId: equipmentId,
            type: type,
            condition: condition,
            reading: reading,
            note: note,
            photoKey: photoKey,
            idempotencyKey: idempotencyKey,
          );

          storage.removePendingEquipmentCheck(idempotencyKey);
          syncedIds.add(equipmentId);
        } catch (e) {
          if (e is ApiException &&
              e.statusCode != null &&
              e.statusCode! >= 400 &&
              e.statusCode! < 500 &&
              e.statusCode != 408 &&
              e.statusCode != 429) {
            // Permanent 4xx rejection; discard to avoid blocking later checks.
            storage.removePendingEquipmentCheck(idempotencyKey);
            continue;
          }
          // Offline or transient failure: stop and retry in order when online.
          break;
        }
      }

      completer.complete(syncedIds);
    } catch (_) {
      if (!completer.isCompleted) {
        completer.complete(syncedIds);
      }
    } finally {
      _activeFlush = null;
    }

    if (onlyForEquipmentId == null) return syncedIds.isNotEmpty;
    return syncedIds.contains(onlyForEquipmentId.trim());
  }
}
