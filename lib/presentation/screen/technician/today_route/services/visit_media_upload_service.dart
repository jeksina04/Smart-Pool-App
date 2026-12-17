import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_visit_media_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_media_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:get_it/get_it.dart';

enum VisitMediaUploadStatus {
  queued,
  waitingWifi,
  uploading,
  failed,
}

class VisitMediaQueueItem {
  final String clientUuid;
  final String visitId;
  final String kind; // 'photo' | 'video'
  final String subject; // 'before' | 'after' | 'filter' | 'equipment'
  final String filePath;
  final bool ownsFileCopy;
  final String mimeType;
  final String checksumSha256;
  final int bytes;
  final int? durationSeconds;
  final String initiateIdempotencyKey;
  final String confirmIdempotencyKey;
  final String status; // 'queued' | 'waiting_wifi' | 'uploading' | 'failed'
  final String? errorMessage;
  final String createdAtIso;
  final String? storageKey;
  final bool photoPutDone;
  final String? uploadId;
  final int? partSize;
  final int? totalParts;
  final List<Map<String, dynamic>> completedParts;
  final Map<String, String> partIdempotencyKeys;

  const VisitMediaQueueItem({
    required this.clientUuid,
    required this.visitId,
    required this.kind,
    required this.subject,
    required this.filePath,
    this.ownsFileCopy = false,
    required this.mimeType,
    required this.checksumSha256,
    required this.bytes,
    this.durationSeconds,
    required this.initiateIdempotencyKey,
    required this.confirmIdempotencyKey,
    this.status = 'queued',
    this.errorMessage,
    required this.createdAtIso,
    this.storageKey,
    this.photoPutDone = false,
    this.uploadId,
    this.partSize,
    this.totalParts,
    this.completedParts = const [],
    this.partIdempotencyKeys = const {},
  });

  bool get isPhoto => kind == 'photo';
  bool get isVideo => kind == 'video';

  VisitMediaUploadStatus get parsedStatus {
    switch (status) {
      case 'waiting_wifi':
        return VisitMediaUploadStatus.waitingWifi;
      case 'uploading':
        return VisitMediaUploadStatus.uploading;
      case 'failed':
        return VisitMediaUploadStatus.failed;
      default:
        return VisitMediaUploadStatus.queued;
    }
  }

  double get persistedProgress {
    final total = totalParts;
    if (total == null || total <= 0) return 0;
    return (completedParts.length / total).clamp(0.0, 1.0);
  }

  VisitMediaQueueItem copyWith({
    String? status,
    String? errorMessage,
    bool clearError = false,
    String? initiateIdempotencyKey,
    String? storageKey,
    bool clearStorageKey = false,
    bool? photoPutDone,
    String? uploadId,
    bool clearUploadId = false,
    int? partSize,
    int? totalParts,
    List<Map<String, dynamic>>? completedParts,
    Map<String, String>? partIdempotencyKeys,
  }) {
    return VisitMediaQueueItem(
      clientUuid: clientUuid,
      visitId: visitId,
      kind: kind,
      subject: subject,
      filePath: filePath,
      ownsFileCopy: ownsFileCopy,
      mimeType: mimeType,
      checksumSha256: checksumSha256,
      bytes: bytes,
      durationSeconds: durationSeconds,
      initiateIdempotencyKey:
          initiateIdempotencyKey ?? this.initiateIdempotencyKey,
      confirmIdempotencyKey: confirmIdempotencyKey,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      createdAtIso: createdAtIso,
      storageKey: clearStorageKey ? null : (storageKey ?? this.storageKey),
      photoPutDone: photoPutDone ?? this.photoPutDone,
      uploadId: clearUploadId ? null : (uploadId ?? this.uploadId),
      partSize: partSize ?? this.partSize,
      totalParts: totalParts ?? this.totalParts,
      completedParts: completedParts ?? this.completedParts,
      partIdempotencyKeys: partIdempotencyKeys ?? this.partIdempotencyKeys,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'clientUuid': clientUuid,
      'visitId': visitId,
      'kind': kind,
      'subject': subject,
      'filePath': filePath,
      'ownsFileCopy': ownsFileCopy,
      'mimeType': mimeType,
      'checksumSha256': checksumSha256,
      'bytes': bytes,
      if (durationSeconds != null) 'durationSeconds': durationSeconds,
      'initiateIdempotencyKey': initiateIdempotencyKey,
      'confirmIdempotencyKey': confirmIdempotencyKey,
      'status': status,
      if (errorMessage != null && errorMessage!.isNotEmpty)
        'errorMessage': errorMessage,
      'createdAtIso': createdAtIso,
      if (storageKey != null) 'storageKey': storageKey,
      'photoPutDone': photoPutDone,
      if (uploadId != null) 'uploadId': uploadId,
      if (partSize != null) 'partSize': partSize,
      if (totalParts != null) 'totalParts': totalParts,
      'completedParts': completedParts,
      'partIdempotencyKeys': partIdempotencyKeys,
    };
  }

  factory VisitMediaQueueItem.fromJson(Map<String, dynamic> raw) {
    final rawCompleted = raw['completedParts'];
    final completed = rawCompleted is List
        ? rawCompleted
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList()
        : <Map<String, dynamic>>[];

    final rawPartKeys = raw['partIdempotencyKeys'];
    final partKeys = <String, String>{};
    if (rawPartKeys is Map) {
      rawPartKeys.forEach((key, value) {
        if (key != null && value != null) {
          partKeys[key.toString()] = value.toString();
        }
      });
    }

    int? parseInt(dynamic v) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v);
      return null;
    }

    return VisitMediaQueueItem(
      clientUuid: raw['clientUuid']?.toString() ?? '',
      visitId: raw['visitId']?.toString() ?? '',
      kind: raw['kind']?.toString() ?? 'photo',
      subject: raw['subject']?.toString() ?? 'before',
      filePath: raw['filePath']?.toString() ?? '',
      ownsFileCopy: raw['ownsFileCopy'] == true,
      mimeType: raw['mimeType']?.toString() ?? 'image/jpeg',
      checksumSha256: raw['checksumSha256']?.toString() ?? '',
      bytes: parseInt(raw['bytes']) ?? 0,
      durationSeconds: parseInt(raw['durationSeconds']),
      initiateIdempotencyKey:
          raw['initiateIdempotencyKey']?.toString() ?? ApiService.generateUuidV4(),
      confirmIdempotencyKey:
          raw['confirmIdempotencyKey']?.toString() ?? ApiService.generateUuidV4(),
      status: raw['status']?.toString() ?? 'queued',
      errorMessage: raw['errorMessage']?.toString(),
      createdAtIso:
          raw['createdAtIso']?.toString() ?? DateTime.now().toIso8601String(),
      storageKey: raw['storageKey']?.toString(),
      photoPutDone: raw['photoPutDone'] == true,
      uploadId: raw['uploadId']?.toString(),
      partSize: parseInt(raw['partSize']),
      totalParts: parseInt(raw['totalParts']),
      completedParts: completed,
      partIdempotencyKeys: partKeys,
    );
  }
}

enum VisitMediaEventType {
  uploaded,
  duplicateDropped,
  failed,
  aborted,
}

class VisitMediaEvent {
  final VisitMediaEventType type;
  final String visitId;
  final String clientUuid;
  final VisitMediaItemModel? item;
  final String? message;

  const VisitMediaEvent({
    required this.type,
    required this.visitId,
    required this.clientUuid,
    this.item,
    this.message,
  });
}

/// Manages T11 photo (upload-url -> PUT -> confirm) and video (multipart
/// initiate -> chunk part-url -> part PUT -> complete / abort) uploads with a
/// persistent offline & Wi-Fi-aware queue.
class VisitMediaUploadService {
  VisitMediaUploadService._();

  static final VisitMediaUploadService instance = VisitMediaUploadService._();

  final ValueNotifier<int> queueVersion = ValueNotifier<int>(0);
  final StreamController<VisitMediaEvent> _eventsController =
      StreamController<VisitMediaEvent>.broadcast();

  Stream<VisitMediaEvent> get events => _eventsController.stream;

  final Set<String> _inFlightUuids = <String>{};
  final Set<String> _abortedUuids = <String>{};
  final Map<String, double> _liveProgress = <String, double>{};

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  StorageService get _storage => GetIt.I.get<StorageService>();

  bool get wifiOnly => _storage.mediaWifiOnly;

  set wifiOnly(bool value) {
    _storage.mediaWifiOnly = value;
    _notifyQueueChanged();
    if (!value) {
      flushPendingMedia();
    }
  }

  void ensureListening() {
    if (_connectivitySub != null) return;
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      if (_hasNetwork(results)) {
        flushPendingMedia();
      }
    });
  }

  double progressFor(VisitMediaQueueItem item) {
    return _liveProgress[item.clientUuid] ?? item.persistedProgress;
  }

  bool isUploading(String clientUuid) => _inFlightUuids.contains(clientUuid);

  List<VisitMediaQueueItem> getAllPendingItems() {
    return _storage.pendingVisitMedia
        .map(VisitMediaQueueItem.fromJson)
        .where((e) => e.clientUuid.isNotEmpty && e.visitId.isNotEmpty)
        .toList();
  }

  List<VisitMediaQueueItem> getPendingItemsForVisit(String visitId) {
    final target = visitId.trim();
    if (target.isEmpty) return const [];
    return _storage
        .getPendingVisitMediaForVisit(target)
        .map(VisitMediaQueueItem.fromJson)
        .where((e) => e.clientUuid.isNotEmpty)
        .toList();
  }

  int pendingCountForVisit(String visitId) =>
      getPendingItemsForVisit(visitId).length;

  int totalPendingCount() => getAllPendingItems().length;

  void _notifyQueueChanged() {
    queueVersion.value = queueVersion.value + 1;
  }

  bool _hasNetwork(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  bool _hasWifiOrEthernet(List<ConnectivityResult> results) =>
      results.contains(ConnectivityResult.wifi) ||
      results.contains(ConnectivityResult.ethernet);

  bool _canUploadWith(
    List<ConnectivityResult> results, {
    bool bypassWifiOnly = false,
  }) {
    if (!_hasNetwork(results)) return false;
    if (wifiOnly && !bypassWifiOnly) {
      return _hasWifiOrEthernet(results);
    }
    return true;
  }

  TechnicianRoutesRepo _createRepo() =>
      TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl());

  Future<MediaUploadUrlResModel> _requestUploadUrl({
    required String visitId,
    required String clientUuid,
    required String mimeType,
    String? idempotencyKey,
  }) {
    if (GetIt.I.isRegistered<GetTechnicianMediaUploadUrl>()) {
      return GetIt.I.get<GetTechnicianMediaUploadUrl>()(
        visitId: visitId,
        clientUuid: clientUuid,
        mimeType: mimeType,
        idempotencyKey: idempotencyKey,
      );
    }
    return _createRepo().getMediaUploadUrl(
      visitId: visitId,
      clientUuid: clientUuid,
      mimeType: mimeType,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<String?> _putToSignedUrl({
    required String uploadUrl,
    required List<int> bytes,
    required String contentType,
  }) {
    if (GetIt.I.isRegistered<UploadMediaBytesToSignedUrl>()) {
      return GetIt.I.get<UploadMediaBytesToSignedUrl>()(
        uploadUrl: uploadUrl,
        bytes: bytes,
        contentType: contentType,
      );
    }
    return _createRepo().uploadMediaBytesToSignedUrl(
      uploadUrl: uploadUrl,
      bytes: bytes,
      contentType: contentType,
    );
  }

  Future<VisitMediaConfirmResModel> _confirmPhotoMedia({
    required String visitId,
    required String storageKey,
    required String mimeType,
    required String checksumSha256,
    required String clientUuid,
    required String subject,
    String? idempotencyKey,
  }) {
    if (GetIt.I.isRegistered<ConfirmTechnicianVisitMedia>()) {
      return GetIt.I.get<ConfirmTechnicianVisitMedia>()(
        visitId: visitId,
        storageKey: storageKey,
        mimeType: mimeType,
        checksumSha256: checksumSha256,
        clientUuid: clientUuid,
        subject: subject,
        idempotencyKey: idempotencyKey,
      );
    }
    return _createRepo().confirmVisitMedia(
      visitId: visitId,
      storageKey: storageKey,
      mimeType: mimeType,
      checksumSha256: checksumSha256,
      clientUuid: clientUuid,
      subject: subject,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<MultipartInitiateResModel> _initiateMultipart({
    required String visitId,
    required String clientUuid,
    required int durationSeconds,
    required int estimatedBytes,
    required String mimeType,
    required String subject,
    String? idempotencyKey,
  }) {
    if (GetIt.I.isRegistered<InitiateTechnicianMultipartMediaUpload>()) {
      return GetIt.I.get<InitiateTechnicianMultipartMediaUpload>()(
        visitId: visitId,
        clientUuid: clientUuid,
        durationSeconds: durationSeconds,
        estimatedBytes: estimatedBytes,
        mimeType: mimeType,
        subject: subject,
        idempotencyKey: idempotencyKey,
      );
    }
    return _createRepo().initiateMultipartMediaUpload(
      visitId: visitId,
      clientUuid: clientUuid,
      durationSeconds: durationSeconds,
      estimatedBytes: estimatedBytes,
      mimeType: mimeType,
      subject: subject,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<MultipartPartUrlResModel> _requestPartUrl({
    required String uploadId,
    required int partNumber,
    String? idempotencyKey,
  }) {
    if (GetIt.I.isRegistered<GetTechnicianMultipartPartUrl>()) {
      return GetIt.I.get<GetTechnicianMultipartPartUrl>()(
        uploadId: uploadId,
        partNumber: partNumber,
        idempotencyKey: idempotencyKey,
      );
    }
    return _createRepo().getMultipartPartUrl(
      uploadId: uploadId,
      partNumber: partNumber,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<VisitMediaConfirmResModel> _completeMultipart({
    required String uploadId,
    required List<Map<String, dynamic>> parts,
    required String checksumSha256,
    String? idempotencyKey,
  }) {
    if (GetIt.I.isRegistered<CompleteTechnicianMultipartMediaUpload>()) {
      return GetIt.I.get<CompleteTechnicianMultipartMediaUpload>()(
        uploadId: uploadId,
        parts: parts,
        checksumSha256: checksumSha256,
        idempotencyKey: idempotencyKey,
      );
    }
    return _createRepo().completeMultipartMediaUpload(
      uploadId: uploadId,
      parts: parts,
      checksumSha256: checksumSha256,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<MultipartAbortResModel> _abortMultipart({
    required String uploadId,
    String? idempotencyKey,
  }) {
    if (GetIt.I.isRegistered<AbortTechnicianMultipartMediaUpload>()) {
      return GetIt.I.get<AbortTechnicianMultipartMediaUpload>()(
        uploadId: uploadId,
        idempotencyKey: idempotencyKey,
      );
    }
    return _createRepo().abortMultipartMediaUpload(
      uploadId: uploadId,
      idempotencyKey: idempotencyKey,
    );
  }

  static String inferPhotoMimeType(String path) {
    final lower = path.trim().toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.heic')) return 'image/heic';
    return 'image/jpeg';
  }

  static String inferVideoMimeType(String path) {
    final lower = path.trim().toLowerCase();
    if (lower.endsWith('.webm')) return 'video/webm';
    return 'video/mp4';
  }

  /// Parses MP4 / MOV `moov -> mvhd` box to get whole duration in seconds.
  static Future<int?> parseVideoDurationSeconds(String path) async {
    final file = File(path);
    if (!await file.exists()) return null;
    RandomAccessFile? raf;
    try {
      raf = await file.open();
      final totalLen = await raf.length();
      var offset = 0;
      while (offset + 8 <= totalLen) {
        await raf.setPosition(offset);
        final header = await raf.read(8);
        if (header.length < 8) break;
        final bd = ByteData.sublistView(header);
        var boxSize = bd.getUint32(0, Endian.big);
        final boxType = String.fromCharCodes(header.sublist(4, 8));
        var headerLen = 8;
        if (boxSize == 1) {
          if (offset + 16 > totalLen) break;
          final ext = await raf.read(8);
          if (ext.length < 8) break;
          boxSize = ByteData.sublistView(ext).getUint64(0, Endian.big);
          headerLen = 16;
        } else if (boxSize == 0) {
          boxSize = totalLen - offset;
        }
        if (boxSize < headerLen || offset + boxSize > totalLen) break;

        if (boxType == 'moov') {
          final moovEnd = offset + boxSize;
          var childOffset = offset + headerLen;
          while (childOffset + 8 <= moovEnd) {
            await raf.setPosition(childOffset);
            final ch = await raf.read(8);
            if (ch.length < 8) break;
            final cbd = ByteData.sublistView(ch);
            var childSize = cbd.getUint32(0, Endian.big);
            final childType = String.fromCharCodes(ch.sublist(4, 8));
            var childHeaderLen = 8;
            if (childSize == 1) {
              final ext = await raf.read(8);
              if (ext.length < 8) break;
              childSize = ByteData.sublistView(ext).getUint64(0, Endian.big);
              childHeaderLen = 16;
            } else if (childSize == 0) {
              childSize = moovEnd - childOffset;
            }
            if (childSize < childHeaderLen || childOffset + childSize > moovEnd) {
              break;
            }
            if (childType == 'mvhd') {
              final payloadLen = childSize - childHeaderLen;
              if (payloadLen >= 20) {
                final payload = await raf.read(payloadLen.clamp(0, 48));
                final pbd = ByteData.sublistView(payload);
                final version = payload[0];
                if (version == 0 && payload.length >= 20) {
                  final timescale = pbd.getUint32(12, Endian.big);
                  final duration = pbd.getUint32(16, Endian.big);
                  if (timescale > 0) {
                    final secs = (duration / timescale).round();
                    return secs < 1 ? 1 : secs;
                  }
                } else if (version == 1 && payload.length >= 32) {
                  final timescale = pbd.getUint32(20, Endian.big);
                  final duration = pbd.getUint64(24, Endian.big);
                  if (timescale > 0) {
                    final secs = (duration / timescale).round();
                    return secs < 1 ? 1 : secs;
                  }
                }
              }
              break;
            }
            childOffset += childSize;
          }
          break;
        }
        offset += boxSize;
      }
    } catch (_) {
      return null;
    } finally {
      await raf?.close();
    }
    return null;
  }

  static Future<String> computeFileSha256(String path) async {
    final file = File(path);
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }

  Future<(String path, bool ownsCopy)> _persistLocalCopy({
    required String sourcePath,
    required String clientUuid,
  }) async {
    final sourceFile = File(sourcePath);
    try {
      final dotIdx = sourcePath.lastIndexOf('.');
      final ext = (dotIdx != -1 && sourcePath.length - dotIdx <= 6)
          ? sourcePath.substring(dotIdx)
          : '';
      final dir = Directory('${Directory.systemTemp.path}/smartpool_visit_media');
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final targetPath = '${dir.path}/$clientUuid$ext';
      if (sourceFile.path != targetPath) {
        await sourceFile.copy(targetPath);
        return (targetPath, true);
      }
    } catch (_) {}
    return (sourcePath, false);
  }

  Future<void> _deleteOwnedCopy(VisitMediaQueueItem item) async {
    if (!item.ownsFileCopy || item.filePath.isEmpty) return;
    try {
      final file = File(item.filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  Future<VisitMediaQueueItem> enqueuePhoto({
    required String visitId,
    required String sourcePath,
    required String subject,
  }) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw const ApiException('Selected photo could not be read.');
    }
    final clientUuid = ApiService.generateUuidV4();
    final (storedPath, ownsCopy) = await _persistLocalCopy(
      sourcePath: sourcePath,
      clientUuid: clientUuid,
    );
    final bytes = await File(storedPath).length();
    final checksum = await computeFileSha256(storedPath);
    final mimeType = inferPhotoMimeType(storedPath);

    final connectivity = await Connectivity().checkConnectivity();
    final initialStatus = _canUploadWith(connectivity)
        ? 'queued'
        : (wifiOnly && _hasNetwork(connectivity) ? 'waiting_wifi' : 'queued');

    final item = VisitMediaQueueItem(
      clientUuid: clientUuid,
      visitId: visitId.trim(),
      kind: 'photo',
      subject: subject.trim(),
      filePath: storedPath,
      ownsFileCopy: ownsCopy,
      mimeType: mimeType,
      checksumSha256: checksum,
      bytes: bytes,
      initiateIdempotencyKey: ApiService.generateUuidV4(),
      confirmIdempotencyKey: ApiService.generateUuidV4(),
      status: initialStatus,
      createdAtIso: DateTime.now().toIso8601String(),
    );

    _storage.upsertPendingVisitMedia(item.toJson());
    _notifyQueueChanged();

    if (_canUploadWith(connectivity)) {
      unawaited(processQueueItem(clientUuid));
    }
    return item;
  }

  Future<VisitMediaQueueItem> enqueueVideo({
    required String visitId,
    required String sourcePath,
    required String subject,
    int? fallbackDurationSeconds,
  }) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw const ApiException('Selected video could not be read.');
    }
    final parsedDuration = await parseVideoDurationSeconds(sourcePath);
    if (parsedDuration != null && parsedDuration > 15) {
      throw const ApiException('Videos must be 15 seconds or less.');
    }
    final durationSeconds =
        (parsedDuration ?? fallbackDurationSeconds ?? 10).clamp(1, 15);

    final clientUuid = ApiService.generateUuidV4();
    final (storedPath, ownsCopy) = await _persistLocalCopy(
      sourcePath: sourcePath,
      clientUuid: clientUuid,
    );
    final bytes = await File(storedPath).length();
    final checksum = await computeFileSha256(storedPath);
    final mimeType = inferVideoMimeType(storedPath);

    final connectivity = await Connectivity().checkConnectivity();
    final initialStatus = _canUploadWith(connectivity)
        ? 'queued'
        : (wifiOnly && _hasNetwork(connectivity) ? 'waiting_wifi' : 'queued');

    final item = VisitMediaQueueItem(
      clientUuid: clientUuid,
      visitId: visitId.trim(),
      kind: 'video',
      subject: subject.trim(),
      filePath: storedPath,
      ownsFileCopy: ownsCopy,
      mimeType: mimeType,
      checksumSha256: checksum,
      bytes: bytes,
      durationSeconds: durationSeconds,
      initiateIdempotencyKey: ApiService.generateUuidV4(),
      confirmIdempotencyKey: ApiService.generateUuidV4(),
      status: initialStatus,
      createdAtIso: DateTime.now().toIso8601String(),
    );

    _storage.upsertPendingVisitMedia(item.toJson());
    _notifyQueueChanged();

    if (_canUploadWith(connectivity)) {
      unawaited(processQueueItem(clientUuid));
    }
    return item;
  }

  Future<void> flushPendingMedia({String? visitId}) async {
    ensureListening();
    final connectivity = await Connectivity().checkConnectivity();
    if (!_hasNetwork(connectivity)) return;

    final items = visitId != null
        ? getPendingItemsForVisit(visitId)
        : getAllPendingItems();

    for (final item in items) {
      if (_inFlightUuids.contains(item.clientUuid)) continue;
      if (!_canUploadWith(connectivity)) {
        if (wifiOnly &&
            item.status != 'waiting_wifi' &&
            item.status != 'failed') {
          _saveItem(item.copyWith(status: 'waiting_wifi', clearError: true));
        }
        continue;
      }
      await processQueueItem(item.clientUuid);
    }
  }

  void _saveItem(VisitMediaQueueItem item) {
    _storage.upsertPendingVisitMedia(item.toJson());
    _notifyQueueChanged();
  }

  Future<void> _removeItem(VisitMediaQueueItem item) async {
    _liveProgress.remove(item.clientUuid);
    _storage.removePendingVisitMedia(item.clientUuid);
    await _deleteOwnedCopy(item);
    _notifyQueueChanged();
  }

  VisitMediaQueueItem? _findItem(String clientUuid) {
    final target = clientUuid.trim();
    for (final raw in _storage.pendingVisitMedia) {
      if (raw['clientUuid']?.toString().trim() == target) {
        return VisitMediaQueueItem.fromJson(raw);
      }
    }
    return null;
  }

  Future<void> sendNow(String clientUuid) async {
    await processQueueItem(clientUuid, bypassWifiOnly: true);
  }

  Future<void> discardOrAbort(String clientUuid) async {
    final item = _findItem(clientUuid);
    if (item == null) return;
    _abortedUuids.add(clientUuid);

    final uploadId = item.uploadId?.trim() ?? '';
    if (uploadId.isNotEmpty) {
      try {
        await _abortMultipart(
          uploadId: uploadId,
          idempotencyKey: ApiService.generateUuidV4(),
        );
      } catch (e) {
        // Ignore 404/already aborted errors; rethrow unexpected 4xx/network?
        final isNotFound = e is ApiException && e.statusCode == 404;
        if (!isNotFound && e is ApiException && !_isOfflineError(e)) {
          _abortedUuids.remove(clientUuid);
          rethrow;
        }
      }
    }

    await _removeItem(item);
    _abortedUuids.remove(clientUuid);
    _eventsController.add(VisitMediaEvent(
      type: VisitMediaEventType.aborted,
      visitId: item.visitId,
      clientUuid: clientUuid,
    ));
  }

  Future<void> processQueueItem(
    String clientUuid, {
    bool bypassWifiOnly = false,
  }) async {
    if (_inFlightUuids.contains(clientUuid)) return;
    final initial = _findItem(clientUuid);
    if (initial == null) return;

    final connectivity = await Connectivity().checkConnectivity();
    if (!_hasNetwork(connectivity)) {
      _saveItem(initial.copyWith(
        status: 'queued',
        errorMessage: 'Waiting for connection',
      ));
      return;
    }
    if (wifiOnly && !bypassWifiOnly && !_hasWifiOrEthernet(connectivity)) {
      _saveItem(initial.copyWith(status: 'waiting_wifi', clearError: true));
      return;
    }

    _inFlightUuids.add(clientUuid);
    _abortedUuids.remove(clientUuid);
    var current = initial.copyWith(status: 'uploading', clearError: true);
    _saveItem(current);

    try {
      if (current.isPhoto) {
        await _uploadPhotoItem(current);
      } else {
        await _uploadVideoItem(current);
      }
    } catch (e) {
      if (_abortedUuids.contains(clientUuid)) {
        return;
      }
      final latest = _findItem(clientUuid);
      if (latest == null) return;

      if (_isDuplicateMediaError(e)) {
        await _removeItem(latest);
        _eventsController.add(VisitMediaEvent(
          type: VisitMediaEventType.duplicateDropped,
          visitId: latest.visitId,
          clientUuid: clientUuid,
          message: 'This photo was already uploaded.',
        ));
        return;
      }

      if (e is ApiException &&
          e.statusCode != null &&
          e.statusCode! >= 400 &&
          e.statusCode! < 500 &&
          e.statusCode != 408 &&
          e.statusCode != 429) {
        // If signed PUT expired before retry, reset upload step and keep or fail cleanly.
        if (e.statusCode == 403 || e.statusCode == 410) {
          _saveItem(latest.copyWith(
            status: 'failed',
            errorMessage: e.message,
            clearStorageKey: true,
            photoPutDone: false,
            clearUploadId: true,
            completedParts: const [],
            initiateIdempotencyKey: ApiService.generateUuidV4(),
          ));
        } else {
          await _removeItem(latest);
        }
        _eventsController.add(VisitMediaEvent(
          type: VisitMediaEventType.failed,
          visitId: latest.visitId,
          clientUuid: clientUuid,
          message: e.message,
        ));
        return;
      }

      final msg = _isOfflineError(e)
          ? 'Waiting for network to resume.'
          : (e is ApiException ? e.message : 'Upload paused — tap Send now.');
      _saveItem(latest.copyWith(
        status: _isOfflineError(e) ? 'queued' : 'failed',
        errorMessage: msg,
      ));
      if (!_isOfflineError(e)) {
        _eventsController.add(VisitMediaEvent(
          type: VisitMediaEventType.failed,
          visitId: latest.visitId,
          clientUuid: clientUuid,
          message: msg,
        ));
      }
    } finally {
      _inFlightUuids.remove(clientUuid);
      _liveProgress.remove(clientUuid);
    }
  }

  Future<void> _uploadPhotoItem(VisitMediaQueueItem item) async {
    var current = item;
    final file = File(current.filePath);
    if (!await file.exists()) {
      await _removeItem(current);
      throw const ApiException(
        'Photo file no longer exists on device.',
        statusCode: 422,
      );
    }

    var storageKey = current.storageKey?.trim() ?? '';
    if (!current.photoPutDone || storageKey.isEmpty) {
      _liveProgress[current.clientUuid] = 0.2;
      _notifyQueueChanged();

      final urlRes = await _requestUploadUrl(
        visitId: current.visitId,
        clientUuid: current.clientUuid,
        mimeType: current.mimeType,
        idempotencyKey: current.initiateIdempotencyKey,
      );
      if (urlRes.success == false) {
        throw ApiException(urlRes.message ?? 'Unable to get upload URL.');
      }

      final uploadUrl = urlRes.data?.uploadUrl?.trim() ?? '';
      storageKey = urlRes.data?.storageKey?.trim() ?? '';
      if (uploadUrl.isEmpty || storageKey.isEmpty) {
        throw const ApiException('Unable to prepare photo upload.');
      }

      _liveProgress[current.clientUuid] = 0.5;
      _notifyQueueChanged();

      final bytes = await file.readAsBytes();
      await _putToSignedUrl(
        uploadUrl: uploadUrl,
        bytes: bytes,
        contentType: current.mimeType,
      );

      current = current.copyWith(
        storageKey: storageKey,
        photoPutDone: true,
      );
      _saveItem(current);
    }

    if (_abortedUuids.contains(current.clientUuid)) return;
    _liveProgress[current.clientUuid] = 0.85;
    _notifyQueueChanged();

    final confirmRes = await _confirmPhotoMedia(
      visitId: current.visitId,
      storageKey: storageKey,
      mimeType: current.mimeType,
      checksumSha256: current.checksumSha256,
      clientUuid: current.clientUuid,
      subject: current.subject,
      idempotencyKey: current.confirmIdempotencyKey,
    );

    if (confirmRes.errorCode == 'DUPLICATE_MEDIA') {
      await _removeItem(current);
      _eventsController.add(VisitMediaEvent(
        type: VisitMediaEventType.duplicateDropped,
        visitId: current.visitId,
        clientUuid: current.clientUuid,
        message: confirmRes.message ?? 'This photo was already uploaded.',
      ));
      return;
    }
    if (confirmRes.success == false) {
      throw ApiException(confirmRes.message ?? 'Unable to save photo.');
    }

    await _removeItem(current);
    _eventsController.add(VisitMediaEvent(
      type: VisitMediaEventType.uploaded,
      visitId: current.visitId,
      clientUuid: current.clientUuid,
      item: confirmRes.item,
    ));
  }

  Future<void> _uploadVideoItem(VisitMediaQueueItem item) async {
    var current = item;
    final file = File(current.filePath);
    if (!await file.exists()) {
      await _removeItem(current);
      throw const ApiException(
        'Video file no longer exists on device.',
        statusCode: 422,
      );
    }

    final fileBytes = await file.length();
    var uploadId = current.uploadId?.trim() ?? '';
    var partSize = current.partSize ?? 2097152;
    var totalParts = current.totalParts ?? ((fileBytes + partSize - 1) ~/ partSize);
    if (totalParts < 1) totalParts = 1;

    if (uploadId.isEmpty) {
      final initRes = await _initiateMultipart(
        visitId: current.visitId,
        clientUuid: current.clientUuid,
        durationSeconds: current.durationSeconds ?? 10,
        estimatedBytes: fileBytes,
        mimeType: current.mimeType,
        subject: current.subject,
        idempotencyKey: current.initiateIdempotencyKey,
      );
      if (initRes.success == false) {
        throw ApiException(initRes.message ?? 'Unable to start video upload.');
      }

      uploadId = initRes.data?.uploadId?.trim() ?? '';
      final storageKey = initRes.data?.storageKey?.trim() ?? '';
      partSize = initRes.data?.partSize ?? 2097152;
      if (uploadId.isEmpty || partSize <= 0) {
        throw const ApiException('Invalid video upload session.');
      }
      totalParts = ((fileBytes + partSize - 1) ~/ partSize).clamp(1, 10000);

      current = current.copyWith(
        uploadId: uploadId,
        storageKey: storageKey,
        partSize: partSize,
        totalParts: totalParts,
      );
      _saveItem(current);
    }

    final completedByPart = <int, String>{};
    for (final p in current.completedParts) {
      final numVal = p['partNumber'];
      final pn = numVal is int ? numVal : int.tryParse(numVal.toString());
      final etag = p['etag']?.toString().trim() ?? '';
      if (pn != null && etag.isNotEmpty) {
        completedByPart[pn] = etag;
      }
    }

    final partKeys = Map<String, String>.from(current.partIdempotencyKeys);
    final raf = await file.open();
    try {
      for (var partNumber = 1; partNumber <= totalParts; partNumber++) {
        if (_abortedUuids.contains(current.clientUuid)) return;
        if (completedByPart.containsKey(partNumber)) continue;

        final partKey = partKeys.putIfAbsent(
          '$partNumber',
          ApiService.generateUuidV4,
        );
        current = current.copyWith(partIdempotencyKeys: partKeys);
        _saveItem(current);

        final partUrlRes = await _requestPartUrl(
          uploadId: uploadId,
          partNumber: partNumber,
          idempotencyKey: partKey,
        );
        if (partUrlRes.success == false) {
          throw ApiException(
            partUrlRes.message ?? 'Unable to prepare video chunk $partNumber.',
          );
        }
        final partUrl = partUrlRes.data?.url?.trim() ?? '';
        if (partUrl.isEmpty) {
          throw const ApiException('Missing signed chunk upload URL.');
        }

        final offset = (partNumber - 1) * partSize;
        final remaining = fileBytes - offset;
        final readLen = remaining < partSize ? remaining : partSize;
        await raf.setPosition(offset);
        final chunk = await raf.read(readLen);

        final etag = await _putToSignedUrl(
          uploadUrl: partUrl,
          bytes: chunk,
          contentType: '',
        );
        if (etag == null || etag.isEmpty) {
          throw const ApiException('Storage did not return an ETag for video chunk.');
        }

        completedByPart[partNumber] = etag;
        final updatedParts = completedByPart.entries
            .map((e) => <String, dynamic>{
                  'partNumber': e.key,
                  'etag': e.value,
                })
            .toList()
          ..sort((a, b) =>
              (a['partNumber'] as int).compareTo(b['partNumber'] as int));

        _liveProgress[current.clientUuid] =
            (updatedParts.length / (totalParts + 0.5)).clamp(0.05, 0.95);
        current = current.copyWith(completedParts: updatedParts);
        _saveItem(current);
      }
    } finally {
      await raf.close();
    }

    if (_abortedUuids.contains(current.clientUuid)) return;

    final sortedParts = completedByPart.entries
        .map((e) => <String, dynamic>{
              'partNumber': e.key,
              'etag': e.value,
            })
        .toList()
      ..sort((a, b) => (a['partNumber'] as int).compareTo(b['partNumber'] as int));

    _liveProgress[current.clientUuid] = 0.98;
    _notifyQueueChanged();

    final completeRes = await _completeMultipart(
      uploadId: uploadId,
      parts: sortedParts,
      checksumSha256: current.checksumSha256,
      idempotencyKey: current.confirmIdempotencyKey,
    );

    if (completeRes.errorCode == 'DUPLICATE_MEDIA') {
      await _removeItem(current);
      _eventsController.add(VisitMediaEvent(
        type: VisitMediaEventType.duplicateDropped,
        visitId: current.visitId,
        clientUuid: current.clientUuid,
        message: completeRes.message ?? 'This video was already uploaded.',
      ));
      return;
    }
    if (completeRes.success == false) {
      throw ApiException(completeRes.message ?? 'Unable to complete video upload.');
    }

    await _removeItem(current);
    _eventsController.add(VisitMediaEvent(
      type: VisitMediaEventType.uploaded,
      visitId: current.visitId,
      clientUuid: current.clientUuid,
      item: completeRes.item,
    ));
  }

  static bool _isDuplicateMediaError(Object error) {
    if (error is ApiException) {
      if (error.code == 'DUPLICATE_MEDIA') return true;
      if (error.statusCode == 422 &&
          error.message.toLowerCase().contains('duplicate')) {
        return true;
      }
    }
    return false;
  }

  static bool _isOfflineError(Object error) {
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
}
