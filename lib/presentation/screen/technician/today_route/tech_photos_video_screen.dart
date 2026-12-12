import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_visit_media_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_detail_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_media_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/screen/technician/today_route/services/visit_media_upload_service.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/presentation/service/toast.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

class _SubjectOption {
  final String key;
  final String label;
  final String subtitle;
  final IconData icon;

  const _SubjectOption({
    required this.key,
    required this.label,
    required this.subtitle,
    required this.icon,
  });
}

const List<_SubjectOption> _subjectOptions = [
  _SubjectOption(
    key: 'before',
    label: 'Before',
    subtitle: 'Pool state on arrival',
    icon: Icons.history_toggle_off,
  ),
  _SubjectOption(
    key: 'after',
    label: 'After',
    subtitle: 'Completed service look',
    icon: Icons.verified_outlined,
  ),
  _SubjectOption(
    key: 'filter',
    label: 'Filter',
    subtitle: 'Cartridge, grid or backwash',
    icon: Icons.filter_alt_outlined,
  ),
  _SubjectOption(
    key: 'equipment',
    label: 'Equipment',
    subtitle: 'Pump, heater or chlorinator',
    icon: Icons.build_circle_outlined,
  ),
];

/// Screen: "T11 · Photos & video"
/// Layout:
/// - Header: Circular back button + dynamic "Photos (X/15) · Video (Y/2)"
/// - 2-column Photo Grid (rounded tiles with subject label + camera add tile)
/// - Geotag caption
/// - Soft blue Upload Queue banner ("Upload queue: X pending — never blocks job completion")
/// - "Videos (Y/2)" section with "Max 15s each · no audio · X.X / 12.0 MB this visit"
/// - Dynamic Video list cards
/// - Record Video button (white pill)
/// - Take Photo button (white pill)
/// - Continue to customer sign-off button (primary blue pill)
class TechPhotosVideoScreen extends StatefulWidget {
  final String? visitId;
  final String? etag;
  final String? customerName;
  final TechnicianVisitDetailData? visitData;

  const TechPhotosVideoScreen({
    super.key,
    this.visitId,
    this.etag,
    this.customerName,
    this.visitData,
  });

  @override
  State<TechPhotosVideoScreen> createState() => _TechPhotosVideoScreenState();
}

class _TechPhotosVideoScreenState extends State<TechPhotosVideoScreen> {
  static const int _maxPhotos = 15;
  static const int _maxVideos = 2;

  final ImagePicker _imagePicker = ImagePicker();
  final VisitMediaUploadService _uploadService = VisitMediaUploadService.instance;

  bool _isLoading = true;
  bool _isPreparingCapture = false;
  String? _loadError;

  List<VisitMediaItemModel> _serverItems = const [];
  int _serverPhotosCount = 0;
  int _serverVideosCount = 0;

  StreamSubscription<VisitMediaEvent>? _eventsSub;

  String get _effectiveVisitId =>
      widget.visitId?.trim().isNotEmpty == true
          ? widget.visitId!.trim()
          : (widget.visitData?.id?.trim() ?? '');

  List<VisitMediaQueueItem> get _pendingItems => _effectiveVisitId.isEmpty
      ? const []
      : _uploadService.getPendingItemsForVisit(_effectiveVisitId);

  List<VisitMediaItemModel> get _serverPhotos =>
      _serverItems.where((e) => e.isPhoto).toList();

  List<VisitMediaItemModel> get _serverVideos =>
      _serverItems.where((e) => e.isVideo).toList();

  List<VisitMediaQueueItem> get _pendingPhotos =>
      _pendingItems.where((e) => e.isPhoto).toList();

  List<VisitMediaQueueItem> get _pendingVideos =>
      _pendingItems.where((e) => e.isVideo).toList();

  int get _displayPhotoCount =>
      (_serverPhotosCount > _serverPhotos.length
          ? _serverPhotosCount
          : _serverPhotos.length) +
      _pendingPhotos.length;

  int get _displayVideoCount =>
      (_serverVideosCount > _serverVideos.length
          ? _serverVideosCount
          : _serverVideos.length) +
      _pendingVideos.length;

  @override
  void initState() {
    super.initState();
    _uploadService.ensureListening();
    _uploadService.queueVersion.addListener(_onQueueChanged);
    _eventsSub = _uploadService.events.listen(_onUploadEvent);
    _loadMedia();
  }

  @override
  void dispose() {
    _uploadService.queueVersion.removeListener(_onQueueChanged);
    _eventsSub?.cancel();
    super.dispose();
  }

  void _onQueueChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onUploadEvent(VisitMediaEvent event) {
    if (!mounted || event.visitId != _effectiveVisitId) return;
    switch (event.type) {
      case VisitMediaEventType.uploaded:
        _loadMedia(silent: true);
        break;
      case VisitMediaEventType.duplicateDropped:
        _showToast(
          event.message ?? 'This photo was already uploaded.',
          isError: false,
        );
        _loadMedia(silent: true);
        break;
      case VisitMediaEventType.failed:
        if (event.message != null && event.message!.isNotEmpty) {
          _showToast(event.message!, isError: true);
        }
        break;
      case VisitMediaEventType.aborted:
        _showToast('Video upload discarded.', isError: false);
        break;
    }
  }

  Future<VisitMediaListResModel> _fetchVisitMedia(String visitId) {
    if (GetIt.I.isRegistered<GetTechnicianVisitMedia>()) {
      return GetIt.I.get<GetTechnicianVisitMedia>()(visitId);
    }
    return TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
        .getVisitMedia(visitId);
  }

  Future<void> _loadMedia({bool silent = false}) async {
    final visitId = _effectiveVisitId;
    if (visitId.isEmpty) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _loadError = 'Visit ID is missing for this stop.';
        });
      }
      return;
    }

    if (!silent && _serverItems.isEmpty) {
      setState(() {
        _isLoading = true;
        _loadError = null;
      });
    }

    try {
      final res = await _fetchVisitMedia(visitId);
      if (!mounted) return;

      if (res.success == false) {
        final msg = res.message ?? 'Unable to load stop media.';
        setState(() {
          _isLoading = false;
          _loadError = _serverItems.isEmpty ? msg : null;
        });
        if (_serverItems.isNotEmpty && !silent) {
          _showToast(msg, isError: true);
        }
        return;
      }

      final data = res.data;
      final serverItems = data?.items ?? const <VisitMediaItemModel>[];
      final serverPhotoCount = data?.photos ??
          serverItems.where((e) => e.isPhoto).length;
      if (GetIt.I.isRegistered<StorageService>()) {
        GetIt.I.get<StorageService>().getOrCreateVisitSession(visitId)
            .uploadedPhotoCount = serverPhotoCount;
      }
      setState(() {
        _serverItems = serverItems;
        _serverPhotosCount = serverPhotoCount;
        _serverVideosCount = data?.videos ?? _serverVideos.length;
        _isLoading = false;
        _loadError = null;
      });
    } catch (e) {
      if (!mounted) return;
      final msg = e is ApiException ? e.message : 'Unable to load stop media.';
      setState(() {
        _isLoading = false;
        _loadError = _serverItems.isEmpty ? msg : null;
      });
      if (_serverItems.isNotEmpty && !silent) {
        _showToast(msg, isError: true);
      }
    }
  }

  void _showToast(String message, {required bool isError}) {
    if (!mounted) return;
    if (GetIt.I.isRegistered<ToastService>()) {
      final toast = GetIt.I.get<ToastService>();
      if (isError) {
        toast.errorToast(context, message);
      } else {
        toast.successToast(context, message);
      }
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? const Color(0xFFDD5A5A) : const Color(0xFF87CC6C),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<(String subject, ImageSource source)?> _showSubjectAndSourceSheet({
    required bool isVideo,
  }) {
    var selectedSubject = _subjectOptions.first.key;
    return showModalBottomSheet<(String, ImageSource)>(
      context: context,
      backgroundColor: AppColors.white,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                    ),
                    16.verticalSpace,
                    Text(
                      isVideo ? 'Tag & record video' : 'Tag & take photo',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkNavy,
                      ),
                    ),
                    4.verticalSpace,
                    Text(
                      isVideo
                          ? 'Choose a label before recording (max 15s, no audio).'
                          : 'Choose a label for this photo before capturing.',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 12.5.sp,
                        color: const Color(0xFF7D8A99),
                      ),
                    ),
                    14.verticalSpace,
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _subjectOptions.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10.w,
                        mainAxisSpacing: 10.h,
                        childAspectRatio: 2.35,
                      ),
                      itemBuilder: (_, idx) {
                        final opt = _subjectOptions[idx];
                        final selected = selectedSubject == opt.key;
                        return InkWell(
                          onTap: () =>
                              setSheetState(() => selectedSubject = opt.key),
                          borderRadius: BorderRadius.circular(14.r),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFFEEF4FF)
                                  : const Color(0xFFF7FAFC),
                              borderRadius: BorderRadius.circular(14.r),
                              border: Border.all(
                                color: selected
                                    ? AppColors.primaryBlue
                                    : const Color(0xFFE0E6ED),
                                width: selected ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  opt.icon,
                                  size: 19.sp,
                                  color: selected
                                      ? AppColors.primaryBlue
                                      : const Color(0xFF7D8A99),
                                ),
                                8.horizontalSpace,
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        opt.label,
                                        style: TextStyle(
                                          fontFamily: AppTypography.poppinsFont,
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.darkNavy,
                                        ),
                                      ),
                                      Text(
                                        opt.subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: AppTypography.poppinsFont,
                                          fontSize: 10.sp,
                                          color: const Color(0xFF7D8A99),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    18.verticalSpace,
                    SizedBox(
                      width: double.infinity,
                      height: 50.h,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.of(sheetCtx)
                            .pop((selectedSubject, ImageSource.camera)),
                        icon: Icon(Icons.camera_alt_outlined, size: 20.sp),
                        label: Text(
                          isVideo ? 'Open Camera' : 'Take Photo',
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: AppColors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25.r),
                          ),
                        ),
                      ),
                    ),
                    8.verticalSpace,
                    SizedBox(
                      width: double.infinity,
                      height: 44.h,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(sheetCtx)
                            .pop((selectedSubject, ImageSource.gallery)),
                        icon: Icon(Icons.photo_library_outlined, size: 18.sp),
                        label: Text(
                          isVideo
                              ? 'Choose Video from Gallery'
                              : 'Choose Photo from Gallery',
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.darkNavy,
                          side: const BorderSide(color: Color(0xFFE0E6ED)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22.r),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<XFile?> _pickMediaWithFallback({
    required bool isVideo,
    required ImageSource preferredSource,
  }) async {
    try {
      return isVideo
          ? await _imagePicker.pickVideo(
              source: preferredSource,
              maxDuration: const Duration(seconds: 15),
            )
          : await _imagePicker.pickImage(
              source: preferredSource,
              imageQuality: 85,
              maxWidth: 1920,
              maxHeight: 1080,
            );
    } on PlatformException catch (e) {
      final code = e.code.toLowerCase();
      if (preferredSource == ImageSource.camera &&
          (code.contains('camera') ||
              code.contains('no_available_camera') ||
              code.contains('unavailable'))) {
        return isVideo
            ? await _imagePicker.pickVideo(
                source: ImageSource.gallery,
                maxDuration: const Duration(seconds: 15),
              )
            : await _imagePicker.pickImage(
                source: ImageSource.gallery,
                imageQuality: 85,
                maxWidth: 1920,
                maxHeight: 1080,
              );
      }
      rethrow;
    }
  }

  Future<void> _takePhoto() async {
    if (_isPreparingCapture) return;
    if (_effectiveVisitId.isEmpty) {
      _showToast('Visit ID is missing for this stop.', isError: true);
      return;
    }
    if (_displayPhotoCount >= _maxPhotos) {
      _showToast('Maximum $_maxPhotos photos per visit.', isError: true);
      return;
    }

    final choice = await _showSubjectAndSourceSheet(isVideo: false);
    if (choice == null || !mounted) return;
    final (subject, source) = choice;

    setState(() => _isPreparingCapture = true);
    try {
      final XFile? photo =
          await _pickMediaWithFallback(isVideo: false, preferredSource: source);
      if (photo == null || !mounted) return;

      await _uploadService.enqueuePhoto(
        visitId: _effectiveVisitId,
        sourcePath: photo.path,
        subject: subject,
      );
    } on PlatformException catch (e) {
      _showToast(e.message ?? 'Unable to capture photo.', isError: true);
    } catch (e) {
      _showToast(
        e is ApiException ? e.message : 'Unable to queue photo.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isPreparingCapture = false);
      }
    }
  }

  Future<void> _recordVideo() async {
    if (_isPreparingCapture) return;
    if (_effectiveVisitId.isEmpty) {
      _showToast('Visit ID is missing for this stop.', isError: true);
      return;
    }
    if (_displayVideoCount >= _maxVideos) {
      _showToast('Maximum $_maxVideos videos per visit.', isError: true);
      return;
    }

    final choice = await _showSubjectAndSourceSheet(isVideo: true);
    if (choice == null || !mounted) return;
    final (subject, source) = choice;

    setState(() => _isPreparingCapture = true);
    try {
      final startedAt = DateTime.now();
      final XFile? video =
          await _pickMediaWithFallback(isVideo: true, preferredSource: source);
      if (video == null || !mounted) return;

      final elapsed = DateTime.now().difference(startedAt).inSeconds;
      final fallbackDuration =
          source == ImageSource.camera ? elapsed.clamp(1, 15) : 10;

      await _uploadService.enqueueVideo(
        visitId: _effectiveVisitId,
        sourcePath: video.path,
        subject: subject,
        fallbackDurationSeconds: fallbackDuration,
      );
    } on PlatformException catch (e) {
      _showToast(e.message ?? 'Unable to record video.', isError: true);
    } catch (e) {
      _showToast(
        e is ApiException ? e.message : 'Unable to queue video.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isPreparingCapture = false);
      }
    }
  }

  Future<void> _onSendNowPressed(VisitMediaQueueItem item) async {
    await _uploadService.sendNow(item.clientUuid);
  }

  Future<void> _onDiscardPressed(VisitMediaQueueItem item) async {
    try {
      await _uploadService.discardOrAbort(item.clientUuid);
    } catch (e) {
      _showToast(
        e is ApiException ? e.message : 'Unable to discard upload.',
        isError: true,
      );
    }
  }

  Future<void> _onSendAllPending() async {
    for (final item in _pendingItems) {
      if (!_uploadService.isUploading(item.clientUuid)) {
        unawaited(_uploadService.sendNow(item.clientUuid));
      }
    }
  }

  Future<void> _openServerVideo(VisitMediaItemModel item) async {
    final rawUrl = item.url?.trim() ?? '';
    if (rawUrl.isEmpty) {
      _showToast('Video URL is not available yet.', isError: true);
      return;
    }
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) {
      _showToast('Invalid video URL.', isError: true);
      return;
    }
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      _showToast('Unable to open video player.', isError: true);
    }
  }

  void _openPhotoPreview({
    String? networkUrl,
    String? localPath,
    required String subject,
    VisitMediaQueueItem? queueItem,
  }) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: EdgeInsets.all(14.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(14.w, 10.h, 8.w, 6.h),
                child: Row(
                  children: [
                    Text(
                      subject.trim().toLowerCase(),
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                    const Spacer(),
                    if (queueItem != null)
                      TextButton(
                        onPressed: () {
                          Navigator.of(dialogCtx).pop();
                          _onDiscardPressed(queueItem);
                        },
                        child: Text(
                          'Discard',
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 12.sp,
                            color: const Color(0xFFFF8A80),
                          ),
                        ),
                      ),
                    IconButton(
                      onPressed: () => Navigator.of(dialogCtx).pop(),
                      icon: const Icon(Icons.close, color: AppColors.white),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 360.h,
                width: double.infinity,
                child: InteractiveViewer(
                  child: (localPath != null && localPath.isNotEmpty)
                      ? Image.file(File(localPath), fit: BoxFit.contain)
                      : Image.network(
                          networkUrl ?? '',
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: Colors.white54,
                              size: 44,
                            ),
                          ),
                        ),
                ),
              ),
              if (queueItem != null &&
                  !_uploadService.isUploading(queueItem.clientUuid))
                Padding(
                  padding: EdgeInsets.all(12.w),
                  child: SizedBox(
                    width: double.infinity,
                    height: 44.h,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(dialogCtx).pop();
                        _onSendNowPressed(queueItem);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22.r),
                        ),
                      ),
                      child: const Text('Send now'),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  String _formatSubjectTitle(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return 'Before';
    return '${s[0].toUpperCase()}${s.substring(1)}';
  }

  String _formatMbNumber(int bytes) {
    if (bytes <= 0) return '0.0';
    return (bytes / (1024 * 1024)).toStringAsFixed(1);
  }

  String _formatSizeMb(int? bytes) {
    final b = bytes ?? 0;
    if (b <= 0) return '0.0 MB';
    return '${(b / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = _pendingItems.length;
    final totalVideoBytes =
        _serverVideos.fold<int>(0, (sum, e) => sum + (e.bytes ?? 0)) +
            _pendingVideos.fold<int>(0, (sum, e) => sum + e.bytes);

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeaderBar(),
            if (_isPreparingCapture)
              const LinearProgressIndicator(
                minHeight: 2,
                color: AppColors.primaryBlue,
                backgroundColor: Color(0xFFEEF4FF),
              ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primaryBlue,
                onRefresh: () async {
                  await _loadMedia();
                  await _uploadService.flushPendingMedia(
                    visitId: _effectiveVisitId,
                  );
                },
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryBlue,
                        ),
                      )
                    : SingleChildScrollView(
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
                            if (_loadError != null &&
                                _serverItems.isEmpty &&
                                _pendingItems.isEmpty)
                              _buildLoadErrorNotice(),
                            // 2-column Photo Grid
                            _buildPhotoGrid(),
                            12.verticalSpace,

                            // Geotag caption
                            Text(
                              'Auto timestamped and geotagged · compressed before upload · duplicate shots are rejected',
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 12.sp,
                                color: const Color(0xFF7D8A99),
                                height: 1.4,
                              ),
                            ),
                            14.verticalSpace,

                            // Upload queue banner (soft blue)
                            _buildUploadQueueBanner(pendingCount),
                            20.verticalSpace,

                            // "Videos" Section Header with dynamic count
                            Text(
                              'Videos ($_displayVideoCount/$_maxVideos)',
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 17.5.sp,
                                fontWeight: FontWeight.w800,
                                color: AppColors.darkNavy,
                              ),
                            ),
                            4.verticalSpace,
                            Text(
                              'Max 15s each · no audio · ${_formatMbNumber(totalVideoBytes)} / 12.0 MB this visit',
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 12.5.sp,
                                color: const Color(0xFF7D8A99),
                              ),
                            ),
                            12.verticalSpace,

                            // Dynamic Video list items (pending + uploaded)
                            ..._pendingVideos.map(
                              (q) => Padding(
                                padding: EdgeInsets.only(bottom: 12.h),
                                child: _buildPendingVideoItemCard(q),
                              ),
                            ),
                            ..._serverVideos.map(
                              (v) => Padding(
                                padding: EdgeInsets.only(bottom: 12.h),
                                child: _buildServerVideoItemCard(v),
                              ),
                            ),
                            8.verticalSpace,

                            // Record Video Button (Opens Camera up to 15s)
                            _buildActionButton(
                              icon: Icons.camera_alt_outlined,
                              label: 'Record Video',
                              onTap: _recordVideo,
                            ),
                            12.verticalSpace,

                            // Take Photo Button
                            _buildActionButton(
                              icon: Icons.camera_alt_outlined,
                              label: 'Take Photo',
                              onTap: _takePhoto,
                            ),
                            16.verticalSpace,

                            // Continue to customer sign-off Button
                            _buildNextButton(),
                            24.verticalSpace,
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

  Widget _buildLoadErrorNotice() {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: AppColors.dueBadgeBg,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _loadError!,
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.notificationAlertText,
                ),
              ),
            ),
            InkWell(
              onTap: () => _loadMedia(),
              child: Text(
                'Retry',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryBlue,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: () => Navigator.of(context).maybePop(),
              borderRadius: BorderRadius.circular(20.r),
              child: Container(
                width: 40.w,
                height: 40.w,
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x0C102A50),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 18.w,
                    color: AppColors.darkNavy,
                  ),
                ),
              ),
            ),
          ),
          Text(
            'Photos ($_displayPhotoCount/$_maxPhotos) · Video ($_displayVideoCount/$_maxVideos)',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 17.5.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.darkNavy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoGrid() {
    final tiles = <Widget>[
      ..._serverPhotos.map(_buildServerPhotoTile),
      ..._pendingPhotos.map(_buildQueuedPhotoTile),
      if (_displayPhotoCount < _maxPhotos) _buildAddPhotoDashedTile(),
    ];

    final rows = <Widget>[];
    for (var i = 0; i < tiles.length; i += 2) {
      final first = tiles[i];
      final second = (i + 1 < tiles.length) ? tiles[i + 1] : null;
      if (rows.isNotEmpty) {
        rows.add(14.verticalSpace);
      }
      rows.add(
        Row(
          children: [
            Expanded(child: first),
            14.horizontalSpace,
            Expanded(child: second ?? const SizedBox.shrink()),
          ],
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _buildServerPhotoTile(VisitMediaItemModel item) {
    final url = item.url?.trim() ?? '';
    return InkWell(
      onTap: () => _openPhotoPreview(
        networkUrl: url,
        subject: item.subject,
      ),
      borderRadius: BorderRadius.circular(18.r),
      child: _buildPhotoTileFrame(
        label: item.subject.trim().isEmpty
            ? 'photo'
            : item.subject.trim().toLowerCase(),
        backgroundChild: url.isNotEmpty
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              )
            : null,
      ),
    );
  }

  Widget _buildQueuedPhotoTile(VisitMediaQueueItem item) {
    final isUploading = _uploadService.isUploading(item.clientUuid);
    final isFailed = item.parsedStatus == VisitMediaUploadStatus.failed;
    return InkWell(
      onTap: () => _openPhotoPreview(
        localPath: item.filePath,
        subject: item.subject,
        queueItem: item,
      ),
      borderRadius: BorderRadius.circular(18.r),
      child: _buildPhotoTileFrame(
        label: item.subject.trim().isEmpty
            ? 'photo'
            : item.subject.trim().toLowerCase(),
        backgroundChild: Image.file(
          File(item.filePath),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
        topCornerBadge: Container(
          padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
          decoration: BoxDecoration(
            color: isFailed
                ? const Color(0xFFC62828)
                : Colors.black.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Text(
            isUploading
                ? 'Uploading'
                : (isFailed
                    ? 'Failed'
                    : (item.parsedStatus == VisitMediaUploadStatus.waitingWifi
                        ? 'Wi-Fi only'
                        : 'Queued')),
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 9.5.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoTileFrame({
    required String label,
    Widget? backgroundChild,
    Widget? topCornerBadge,
  }) {
    return Container(
      height: 110.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF86ACEC), Color(0xFF5E93EA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12102A50),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (backgroundChild != null) backgroundChild,
          if (backgroundChild != null)
            Container(color: Colors.black.withValues(alpha: 0.25)),
          Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.white,
              ),
            ),
          ),
          if (topCornerBadge != null)
            Positioned(
              top: 8.h,
              right: 8.w,
              child: topCornerBadge,
            ),
        ],
      ),
    );
  }

  Widget _buildAddPhotoDashedTile() {
    return InkWell(
      onTap: _takePhoto,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        height: 110.h,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: const Color(0xFFCCE1FD),
            width: 1.5,
          ),
        ),
        child: Center(
          child: Icon(
            Icons.camera_alt_outlined,
            size: 28.w,
            color: AppColors.primaryBlue,
          ),
        ),
      ),
    );
  }

  Widget _buildUploadQueueBanner(int pendingCount) {
    return InkWell(
      onTap: pendingCount > 0 ? _onSendAllPending : () => _loadMedia(),
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: const Color(0xFFEEF4FF),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.refresh_rounded,
              size: 18.w,
              color: AppColors.primaryBlue,
            ),
            10.horizontalSpace,
            Expanded(
              child: Text(
                'Upload queue: $pendingCount pending — never blocks job completion',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryBlue,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServerVideoItemCard(VisitMediaItemModel item) {
    final title =
        '${_formatSubjectTitle(item.subject)} · ${item.durationSeconds ?? 0}s';
    final size = '${_formatSizeMb(item.bytes)} · no audio';
    final badge = item.visibleToCustomer ? null : 'Office only';
    final wifiLabel = _uploadService.wifiOnly ? 'Wi-Fi only' : 'Auto sync';

    return InkWell(
      onTap: () => _openServerVideo(item),
      borderRadius: BorderRadius.circular(18.r),
      child: _buildVideoCardShell(
        title: title,
        subtitle: size,
        badge: badge,
        leftActionLabel: wifiLabel,
        onLeftActionTap: () => setState(
          () => _uploadService.wifiOnly = !_uploadService.wifiOnly,
        ),
        rightActionLabel: 'Play',
        onRightActionTap: () => _openServerVideo(item),
      ),
    );
  }

  Widget _buildPendingVideoItemCard(VisitMediaQueueItem item) {
    final isUploading = _uploadService.isUploading(item.clientUuid);
    final progress = _uploadService.progressFor(item);
    final title =
        '${_formatSubjectTitle(item.subject)} · ${item.durationSeconds ?? 0}s';

    String subtitle = '${_formatSizeMb(item.bytes)} · no audio';
    if (isUploading && item.totalParts != null) {
      final partNum =
          (item.completedParts.length + 1).clamp(1, item.totalParts!);
      subtitle =
          '${_formatSizeMb(item.bytes)} · uploading part $partNum/${item.totalParts}';
    } else if (item.parsedStatus == VisitMediaUploadStatus.failed &&
        item.errorMessage?.isNotEmpty == true) {
      subtitle = '${_formatSizeMb(item.bytes)} · ${item.errorMessage}';
    }

    final leftLabel = _uploadService.wifiOnly ? 'Wi-Fi only' : 'Auto sync';

    return _buildVideoCardShell(
      title: title,
      subtitle: subtitle,
      badge: 'Office only',
      leftActionLabel: leftLabel,
      onLeftActionTap: () => setState(
        () => _uploadService.wifiOnly = !_uploadService.wifiOnly,
      ),
      rightActionLabel: isUploading ? 'Abort' : 'Send now',
      rightActionColor:
          isUploading ? const Color(0xFFC62828) : AppColors.primaryBlue,
      onRightActionTap: () =>
          isUploading ? _onDiscardPressed(item) : _onSendNowPressed(item),
      secondaryRightLabel: isUploading ? null : 'Discard',
      onSecondaryRightTap: isUploading ? null : () => _onDiscardPressed(item),
      progress: (isUploading || progress > 0) ? progress : null,
    );
  }

  Widget _buildVideoCardShell({
    required String title,
    required String subtitle,
    String? badge,
    required String leftActionLabel,
    required VoidCallback onLeftActionTap,
    required String rightActionLabel,
    required VoidCallback onRightActionTap,
    Color rightActionColor = AppColors.primaryBlue,
    String? secondaryRightLabel,
    VoidCallback? onSecondaryRightTap,
    double? progress,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.camera_alt_outlined,
                size: 20.w,
                color: AppColors.darkNavy,
              ),
              10.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkNavy,
                      ),
                    ),
                    2.verticalSpace,
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 12.sp,
                        color: const Color(0xFF7D8A99),
                      ),
                    ),
                  ],
                ),
              ),
              if (badge != null)
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF4FF),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
            ],
          ),
          if (progress != null) ...[
            10.verticalSpace,
            ClipRRect(
              borderRadius: BorderRadius.circular(3.r),
              child: LinearProgressIndicator(
                value: progress > 0 ? progress : null,
                minHeight: 3.h,
                color: AppColors.primaryBlue,
                backgroundColor: const Color(0xFFEEF4FF),
              ),
            ),
          ],
          12.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: onLeftActionTap,
                child: Text(
                  leftActionLabel,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.sp,
                    color: const Color(0xFF7D8A99),
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (secondaryRightLabel != null &&
                      onSecondaryRightTap != null) ...[
                    InkWell(
                      onTap: onSecondaryRightTap,
                      child: Text(
                        secondaryRightLabel,
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF7D8A99),
                        ),
                      ),
                    ),
                    14.horizontalSpace,
                  ],
                  InkWell(
                    onTap: onRightActionTap,
                    child: Text(
                      rightActionLabel,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
                        color: rightActionColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Container(
      width: double.infinity,
      height: 52.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(26.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06102A50),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isPreparingCapture ? null : onTap,
          borderRadius: BorderRadius.circular(26.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 20.w,
                color: AppColors.darkNavy,
              ),
              8.horizontalSpace,
              Text(
                label,
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkNavy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNextButton() {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: ElevatedButton(
        onPressed: () {
          Navigator.of(context).pushNamed(
            Routes.techCustomerSignOff,
            arguments: <String, dynamic>{
              'visitId': _effectiveVisitId,
              'etag': widget.etag,
              'customerName': widget.customerName,
              'visitData': widget.visitData,
            },
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26.r),
          ),
        ),
        child: Text(
          'Continue to customer sign-off',
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 15.5.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }
}
