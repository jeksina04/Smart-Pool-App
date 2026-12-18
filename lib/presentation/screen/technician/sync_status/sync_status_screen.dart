import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_sync_status_model.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/today_route/services/visit_media_upload_service.dart';
import 'package:flutter_skeleton/presentation/service/technician_sync_service.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import 'widgets/sync_item_row.dart';
import 'widgets/sync_status_header_bar.dart';

/// Screen: "Sync status" (T27) for technician offline & cloud sync overview
class SyncStatusScreen extends StatefulWidget {
  const SyncStatusScreen({super.key});

  @override
  State<SyncStatusScreen> createState() => _SyncStatusScreenState();
}

class _SyncStatusScreenState extends State<SyncStatusScreen> {
  bool _isLoading = true;
  bool _isSyncing = false;
  bool _isPullingRoute = false;
  bool _isUpdatingPrimary = false;
  bool _isOffline = false;
  bool _isPrimaryDevice = true;

  TechnicianSyncStatusData? _syncStatus;
  String? _pendingFlushIdempotencyKey;
  String? _pendingPrimaryIdempotencyKey;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  @override
  void initState() {
    super.initState();
    _connectivitySub = Connectivity()
        .onConnectivityChanged
        .listen((List<ConnectivityResult> results) {
      final offline = results.every((r) => r == ConnectivityResult.none);
      if (mounted && offline != _isOffline) {
        setState(() => _isOffline = offline);
      }
      if (!offline && mounted) {
        _loadSyncStatus(showLoader: false);
      }
    });
    VisitMediaUploadService.instance.queueVersion
        .addListener(_onMediaQueueChanged);
    _loadSyncStatus(showLoader: true);
  }

  void _onMediaQueueChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    VisitMediaUploadService.instance.queueVersion
        .removeListener(_onMediaQueueChanged);
    super.dispose();
  }

  Future<void> _loadSyncStatus({bool showLoader = false}) async {
    if (showLoader && mounted) {
      setState(() => _isLoading = true);
    }

    final storage = GetIt.I.get<StorageService>();
    final interactor = GetIt.I.get<Interactor>();
    final deviceId = storage.techDeviceId;

    final hasNet = await TechnicianSyncService.instance.hasNetworkConnection();
    if (!hasNet) {
      if (mounted) {
        setState(() {
          _isOffline = true;
          _isLoading = false;
        });
      }
      return;
    }

    try {
      final results = await Future.wait<dynamic>([
        interactor.getTechnicianSyncStatus(deviceId: deviceId),
        interactor
            .getTechnicianDevices()
            .catchError((_) => TechnicianDevicesResModel()),
      ]);
      if (!mounted) return;

      final statusRes = results[0] as TechnicianSyncStatusResModel;
      final devicesRes = results[1] as TechnicianDevicesResModel;
      final statusData = statusRes.data;

      if (statusData != null && (statusData.cursor ?? '').trim().isNotEmpty) {
        storage.syncCursor = statusData.parsedCursor;
      }

      bool? resolvedPrimary = statusData?.isPrimaryForRoute;
      if (resolvedPrimary == null) {
        for (final d in devicesRes.devices) {
          if (d.deviceId?.trim() == deviceId.trim()) {
            resolvedPrimary = d.isPrimaryForRoute;
            break;
          }
        }
      }

      setState(() {
        _syncStatus = statusData ?? _syncStatus;
        if (resolvedPrimary != null) {
          _isPrimaryDevice = resolvedPrimary;
        }
        _isOffline = false;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final msg = e is HttpException ? e.message.toLowerCase() : e.toString().toLowerCase();
      final offlineErr = e is SocketException ||
          msg.contains('internet not connected') ||
          msg.contains('socketexception');
      setState(() {
        _isOffline = offlineErr;
        _isLoading = false;
      });
    }
  }

  Future<void> _pullLatestRoute() async {
    setState(() => _isPullingRoute = true);
    try {
      final interactor = GetIt.I.get<Interactor>();
      final res = await interactor.getTechnicianTodayRoutes.invoke();
      if (res.data != null) {
        final storage = GetIt.I.get<StorageService>();
        storage.todayRoutes = res;
        storage.isRouteUpdated = false;
        final routes = res.data?.routes;
        final todayRoute = (routes != null && routes.isNotEmpty)
            ? routes.firstWhere(
                (r) => r.isToday == true,
                orElse: () => routes.first,
              )
            : null;
        if (todayRoute?.publishVersion != null) {
          storage.cachedPublishVersion = todayRoute!.publishVersion!;
        }
      }
      await _loadSyncStatus(showLoader: false);
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() => _isPullingRoute = false);
      }
    }
  }

  Future<void> _onSyncNowPressed() async {
    if (_isSyncing) return;

    final hasNet = await TechnicianSyncService.instance.hasNetworkConnection();
    if (!hasNet) {
      if (mounted) {
        setState(() => _isOffline = true);
        _showToast('You are offline. Connect to internet to sync.');
      }
      return;
    }

    _pendingFlushIdempotencyKey ??= ApiService.generateUuidV4();
    setState(() => _isSyncing = true);

    try {
      final outcome = await TechnicianSyncService.instance.syncNow(
        idempotencyKey: _pendingFlushIdempotencyKey,
      );
      if (!mounted) return;

      _pendingFlushIdempotencyKey = null;
      await _loadSyncStatus(showLoader: false);
      if (!mounted) return;

      if (outcome.rejectedMessages.isNotEmpty) {
        _showToast(outcome.rejectedMessages.first);
      } else if (outcome.retryMessages.isNotEmpty) {
        _showToast(outcome.retryMessages.first);
      } else if (outcome.allCleared) {
        _showToast('All synced with the office.');
      } else {
        _showToast('Some items remain queued. Try syncing again.');
      }
    } catch (e) {
      if (!mounted) return;
      final msg = e is HttpException ? e.message : 'Sync failed. Please try again.';
      final offlineErr = e is SocketException ||
          msg.toLowerCase().contains('internet not connected');
      setState(() {
        _isOffline = offlineErr;
      });
      _showToast(msg);
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }

  Future<void> _onTogglePrimaryDevice(bool nextValue) async {
    if (_isUpdatingPrimary) return;

    final previous = _isPrimaryDevice;
    _pendingPrimaryIdempotencyKey ??= ApiService.generateUuidV4();
    setState(() {
      _isPrimaryDevice = nextValue;
      _isUpdatingPrimary = true;
    });

    try {
      final res = await TechnicianSyncService.instance.registerCurrentDevice(
        isPrimaryForRoute: nextValue,
        idempotencyKey: _pendingPrimaryIdempotencyKey,
      );
      if (!mounted) return;
      _pendingPrimaryIdempotencyKey = null;

      final serverFlag = res.device?.isPrimaryForRoute;
      setState(() {
        if (serverFlag != null) {
          _isPrimaryDevice = serverFlag;
        }
        _isUpdatingPrimary = false;
      });
      _showToast(
        _isPrimaryDevice
            ? 'Set as primary device for route.'
            : 'Primary device turned off for this device.',
      );
    } catch (e) {
      if (!mounted) return;
      _pendingPrimaryIdempotencyKey = null;
      setState(() {
        _isPrimaryDevice = previous;
        _isUpdatingPrimary = false;
      });
      final msg = e is HttpException
          ? e.message
          : 'Could not update primary device setting.';
      _showToast(msg);
    }
  }

  void _showToast(String message) {
    if (!mounted || message.trim().isEmpty) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  String _lookupCustomerNameForVisit(String? visitId) {
    final target = visitId?.trim() ?? '';
    if (target.isEmpty) return '';
    final routes = GetIt.I.get<StorageService>().todayRoutes?.data?.routes;
    if (routes == null) return '';
    for (final route in routes) {
      for (final stop in route.stops ?? const []) {
        if (stop.visitId?.trim() == target) {
          return stop.customerName?.trim() ?? '';
        }
      }
    }
    return '';
  }

  List<SyncItemModel> _buildSyncRows() {
    final storage = GetIt.I.get<StorageService>();
    final rows = <SyncItemModel>[];

    // 1. Phone's own queued jobs (visit_start / visit)
    for (final raw in storage.offlineSyncQueue) {
      final entityType =
          (raw['entityType'] ?? raw['type'] ?? '').toString().trim();
      final visitId = raw['visitId']?.toString();
      final customerName = _lookupCustomerNameForVisit(visitId);
      final prefix = entityType == 'visit_start' ? 'Start job' : 'Job';
      final title =
          customerName.isNotEmpty ? '$prefix · $customerName' : prefix;
      rows.add(
        SyncItemModel(
          title: title,
          iconType: SyncItemIconType.document,
          badgeType: SyncItemBadgeType.queued,
          badgeText: 'Waiting',
        ),
      );
    }

    // 2. Phone's own queued photos/videos
    final pendingMedia = VisitMediaUploadService.instance.getAllPendingItems();
    for (final media in pendingMedia) {
      final customerName = _lookupCustomerNameForVisit(media.visitId);
      final label = media.isVideo ? 'Video' : 'Photo';
      final title =
          customerName.isNotEmpty ? '$label · $customerName' : label;
      final progress = VisitMediaUploadService.instance.progressFor(media);
      if (media.parsedStatus == VisitMediaUploadStatus.uploading &&
          progress > 0) {
        final pct = (progress * 100).round().clamp(1, 99);
        rows.add(
          SyncItemModel(
            title: title,
            iconType: SyncItemIconType.camera,
            badgeType: SyncItemBadgeType.percentage,
            badgeText: '$pct%',
          ),
        );
      } else if (media.parsedStatus == VisitMediaUploadStatus.failed) {
        rows.add(
          SyncItemModel(
            title: title,
            subtitle: media.errorMessage,
            iconType: SyncItemIconType.camera,
            badgeType: SyncItemBadgeType.retry,
            badgeText: 'Retry',
          ),
        );
      } else {
        rows.add(
          SyncItemModel(
            title: title,
            iconType: SyncItemIconType.camera,
            badgeType: SyncItemBadgeType.queued,
            badgeText: media.parsedStatus == VisitMediaUploadStatus.waitingWifi
                ? 'Wi-Fi'
                : 'Waiting',
          ),
        );
      }
    }

    // 3. Phone's own queued equipment checks
    for (final check in storage.pendingEquipmentChecks) {
      final note = check['type']?.toString().trim() ?? '';
      rows.add(
        SyncItemModel(
          title: note.isNotEmpty ? 'Equipment · $note' : 'Equipment check',
          iconType: SyncItemIconType.document,
          badgeType: SyncItemBadgeType.queued,
          badgeText: 'Waiting',
        ),
      );
    }

    // 4. Recent server items from GET /sync/status
    for (final item in _syncStatus?.recent ?? const []) {
      final entityLower = (item.entityType ?? '').toLowerCase();
      final isMedia = entityLower.contains('photo') ||
          entityLower.contains('media') ||
          entityLower.contains('video');

      String title = item.title?.trim() ?? '';
      if (title.isEmpty) {
        if (isMedia) {
          final cnt = item.count;
          title = (cnt != null && cnt > 1) ? 'Photos ×$cnt' : 'Photos';
        } else {
          final customer = item.customerName?.trim() ?? '';
          final prefix = entityLower == 'visit_start' ? 'Start job' : 'Job';
          title = customer.isNotEmpty ? '$prefix · $customer' : prefix;
        }
      }

      final statusLower = (item.status ?? '').toLowerCase();
      SyncItemBadgeType badgeType;
      String badgeText;
      if (statusLower == 'synced') {
        badgeType = SyncItemBadgeType.synced;
        badgeText = 'Synced';
      } else if (statusLower == 'rejected') {
        badgeType = SyncItemBadgeType.retry;
        badgeText = 'Rejected';
      } else if (statusLower == 'failed' || statusLower == 'conflict') {
        badgeType = SyncItemBadgeType.retry;
        badgeText = 'Retry';
      } else {
        badgeType = SyncItemBadgeType.queued;
        badgeText = 'Queued';
      }

      rows.add(
        SyncItemModel(
          title: title,
          subtitle: item.errorMessage,
          iconType:
              isMedia ? SyncItemIconType.camera : SyncItemIconType.document,
          badgeType: badgeType,
          badgeText: badgeText,
        ),
      );
    }

    return rows;
  }

  String _formatRelativeTime(String? iso) {
    if (iso == null || iso.trim().isEmpty) return '';
    try {
      final dt = DateTime.parse(iso.trim()).toLocal();
      final diff = DateTime.now().difference(dt);
      if (diff.inSeconds < 60) return 'just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    } catch (_) {
      return '';
    }
  }

  String _formatWebSyncTimestamp(String? iso) {
    if (iso == null || iso.trim().isEmpty) return 'Never';
    try {
      final dt = DateTime.parse(iso.trim()).toLocal();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final target = DateTime(dt.year, dt.month, dt.day);
      final timeStr = DateFormat('h:mm a').format(dt);
      if (target == today) return 'Today $timeStr';
      if (target == today.subtract(const Duration(days: 1))) {
        return 'Yesterday $timeStr';
      }
      return '${DateFormat('d MMM').format(dt)}, $timeStr';
    } catch (_) {
      return iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localCounts = TechnicianSyncService.instance.getLocalQueueCounts();
    final syncRows = _buildSyncRows();
    final webSyncItems = <SyncItemModel>[
      SyncItemModel(
        title: 'Data synced from web',
        iconType: SyncItemIconType.cloud,
        trailingText: _formatWebSyncTimestamp(_syncStatus?.lastDownloadAt),
      ),
      SyncItemModel(
        title: 'Data synced to web',
        iconType: SyncItemIconType.cloud,
        trailingText: _formatWebSyncTimestamp(_syncStatus?.lastUploadAt),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            SyncStatusHeaderBar(
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: _isLoading && _syncStatus == null
                  ? const FullScreenLoader()
                  : RefreshIndicator(
                      onRefresh: () => _loadSyncStatus(showLoader: false),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 8.h,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSyncStatusBanner(localCounts),
                            16.verticalSpace,

                            _buildPendingOverviewCard(localCounts),
                            16.verticalSpace,

                            if (syncRows.isNotEmpty) ...[
                              Container(
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(20.r),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x08102A50),
                                      blurRadius: 10,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: List.generate(syncRows.length, (i) {
                                    final item = syncRows[i];
                                    return Column(
                                      children: [
                                        SyncItemRow(item: item),
                                        if (i != syncRows.length - 1)
                                          const Divider(
                                            height: 1,
                                            thickness: 1,
                                            color: Color(0xFFF0F3F6),
                                          ),
                                      ],
                                    );
                                  }),
                                ),
                              ),
                              16.verticalSpace,
                            ],

                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(20.r),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x08102A50),
                                    blurRadius: 10,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                children:
                                    List.generate(webSyncItems.length, (index) {
                                  final item = webSyncItems[index];
                                  return Column(
                                    children: [
                                      SyncItemRow(item: item),
                                      if (index != webSyncItems.length - 1)
                                        const Divider(
                                          height: 1,
                                          thickness: 1,
                                          color: Color(0xFFF0F3F6),
                                        ),
                                    ],
                                  );
                                }),
                              ),
                            ),
                            16.verticalSpace,

                            _buildPrimaryDeviceCard(),
                            24.verticalSpace,

                            _buildSyncNowButton(localCounts),
                            16.verticalSpace,
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSyncStatusBanner(TechnicianLocalQueueCounts localCounts) {
    final storage = GetIt.I.get<StorageService>();
    final isRouteUpdated = storage.isRouteUpdated;

    if (isRouteUpdated) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3E2),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: const Color(0xFFFCD34D),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.update_rounded,
              size: 20.w,
              color: const Color(0xFFB57008),
            ),
            8.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Route updated',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFB57008),
                    ),
                  ),
                  Text(
                    'Customer unavailable or schedule re-planned on server.',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 11.5.sp,
                      color: const Color(0xFF7A4B04),
                    ),
                  ),
                ],
              ),
            ),
            8.horizontalSpace,
            TextButton(
              onPressed: _isPullingRoute ? null : _pullLatestRoute,
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFB57008),
                foregroundColor: AppColors.white,
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: _isPullingRoute
                  ? SizedBox(
                      width: 14.w,
                      height: 14.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      'Pull now',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
            ),
          ],
        ),
      );
    }

    final relUpload = _formatRelativeTime(_syncStatus?.lastUploadAt);

    if (_isOffline) {
      final text = relUpload.isNotEmpty
          ? 'Offline · last sync $relUpload'
          : 'Offline · waiting for connection';
      return _buildStatusStrip(
        bgColor: const Color(0xFFFDF0F0),
        textColor: const Color(0xFFC5221F),
        icon: Icons.wifi_off_rounded,
        text: text,
      );
    }

    if (!localCounts.isEmpty) {
      final text = relUpload.isNotEmpty
          ? 'Pending sync · last sync $relUpload'
          : 'Pending sync · ${localCounts.total} ${localCounts.total == 1 ? 'item' : 'items'} waiting';
      return _buildStatusStrip(
        bgColor: const Color(0xFFFDF0F0),
        textColor: const Color(0xFFC5221F),
        icon: Icons.sync_problem_rounded,
        text: text,
      );
    }

    final syncedText =
        relUpload.isNotEmpty ? 'All synced · $relUpload' : 'All synced';
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F6ED),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            AppAssets.icCheck,
            width: 18.w,
            height: 18.w,
            colorFilter: const ColorFilter.mode(
              Color(0xFF168A54),
              BlendMode.srcIn,
            ),
          ),
          8.horizontalSpace,
          Expanded(
            child: Text(
              syncedText,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF168A54),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusStrip({
    required Color bgColor,
    required Color textColor,
    required IconData icon,
    required String text,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18.w, color: textColor),
          8.horizontalSpace,
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingOverviewCard(TechnicianLocalQueueCounts counts) {
    final jobsLabel = '${counts.jobs} ${counts.jobs == 1 ? 'job' : 'jobs'}';
    final photosLabel =
        '${counts.photos} ${counts.photos == 1 ? 'photo' : 'photos'}';
    final itemsLabel =
        '${counts.items} ${counts.items == 1 ? 'item' : 'items'}';
    final serverReported = _syncStatus?.reportedQueueCount;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pending',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.sp,
              fontWeight: FontWeight.w400,
              color: AppColors.textGrey,
            ),
          ),
          4.verticalSpace,
          Text(
            '$jobsLabel · $photosLabel · $itemsLabel',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.darkNavy,
            ),
          ),
          if (serverReported != null && serverReported > 0) ...[
            4.verticalSpace,
            Text(
              'Server last reported: $serverReported pending',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w400,
                color: AppColors.textGrey,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPrimaryDeviceCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Primary device for route',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
                4.verticalSpace,
                Text(
                  'Turn this on for the one device you work from. If you use both a phone and a tablet, only one should be on — otherwise your route stops duplicate.',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textGrey,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          12.horizontalSpace,
          Padding(
            padding: EdgeInsets.only(top: 4.h),
            child: Switch(
              value: _isPrimaryDevice,
              onChanged: _isUpdatingPrimary ? null : _onTogglePrimaryDevice,
              activeThumbColor: AppColors.white,
              activeTrackColor: AppColors.primaryBlue,
              inactiveThumbColor: AppColors.white,
              inactiveTrackColor: const Color(0xFFD8DFE7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncNowButton(TechnicianLocalQueueCounts localCounts) {
    final hasWorkToSync = !localCounts.isEmpty || _isOffline;
    final label = _isSyncing
        ? 'Syncing...'
        : (hasWorkToSync ? 'Sync now' : 'Up to date');

    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: ElevatedButton(
        onPressed: _isSyncing
            ? null
            : () {
                if (!hasWorkToSync) {
                  Navigator.of(context).maybePop(true);
                } else {
                  _onSyncNowPressed();
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          disabledBackgroundColor: AppColors.primaryBlue.withValues(alpha: 0.7),
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26.r),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isSyncing)
              SizedBox(
                width: 18.w,
                height: 18.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.white,
                ),
              )
            else
              SvgPicture.asset(
                AppAssets.icSync,
                width: 18.w,
                height: 18.w,
                colorFilter: const ColorFilter.mode(
                  AppColors.white,
                  BlendMode.srcIn,
                ),
              ),
            8.horizontalSpace,
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
