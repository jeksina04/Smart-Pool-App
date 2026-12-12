import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';

import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_equipment_detail_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_equipment_detail_model.dart';
import 'package:flutter_skeleton/domain/model/technician_pool_equipment_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'services/equipment_check_sync_service.dart';
import 'widgets/equipment_formatters.dart';
import 'widgets/log_equipment_check_bottom_sheet.dart';

/// Screen: "T30 · Stop detail — Equipment detail (e.g. Salt cell, Pump, Filter)"
/// Loads live details via GET /api/mob/technician/equipment/{id} when equipmentId
/// is provided, falling back to constructor props when opened in preview mode.
class TechEquipmentDetailScreen extends StatefulWidget {
  final String? equipmentId;
  final List<EquipmentTypeOptionModel>? equipmentTypes;
  final String title;
  final String makeModel;
  final String serial;
  final String fittedDate;
  final String warranty;
  final String condition;
  final Color conditionBgColor;
  final Color conditionTextColor;
  final List<EquipmentHistoryItem> history;
  final String? adviceNotice;

  const TechEquipmentDetailScreen({
    super.key,
    this.equipmentId,
    this.equipmentTypes,
    this.title = 'Salt cell',
    this.makeModel = 'Hayward T-Cell-15',
    this.serial = 'TC15-88213',
    this.fittedDate = '14 Mar 2025',
    this.warranty = 'Until Mar 2028',
    this.condition = 'Watch',
    this.conditionBgColor = const Color(0xFFFEF3E2),
    this.conditionTextColor = const Color(0xFFB57008),
    this.history = const [
      EquipmentHistoryItem(
        iconType: EquipmentHistoryIconType.check,
        title: 'Output checked',
        subtitle: '28 Jul · reading 2.9 ppm',
        author: 'Ray',
      ),
      EquipmentHistoryItem(
        iconType: EquipmentHistoryIconType.wrench,
        title: 'Cleaned',
        subtitle: '14 Jun · scale build-up removed',
        author: 'Dan',
      ),
      EquipmentHistoryItem(
        iconType: EquipmentHistoryIconType.plus,
        title: 'Fitted',
        subtitle: '14 Mar 2025',
        author: 'Ray',
      ),
    ],
    this.adviceNotice =
        '14 months old. Cell output drops noticeably after about 3 years — worth quoting a replacement before next season.',
  });

  @override
  State<TechEquipmentDetailScreen> createState() =>
      _TechEquipmentDetailScreenState();
}

class _TechEquipmentDetailScreenState extends State<TechEquipmentDetailScreen> {
  TechnicianEquipmentDetailData? _detailData;
  bool _isLoading = false;
  String? _errorMessage;
  String? _overrideCondition;
  final List<EquipmentHistoryItem> _loggedHistory = <EquipmentHistoryItem>[];
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  bool get _hasEquipmentId =>
      widget.equipmentId != null && widget.equipmentId!.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    EquipmentCheckSyncService.instance.ensureListening();
    _connectivitySub = Connectivity()
        .onConnectivityChanged
        .listen((List<ConnectivityResult> results) async {
      if (!mounted) return;
      if (results.any((r) => r != ConnectivityResult.none) && _hasEquipmentId) {
        final didSync =
            await EquipmentCheckSyncService.instance.flushPendingChecks(
          onlyForEquipmentId: widget.equipmentId,
        );
        if (didSync && mounted) {
          await _fetchEquipmentDetail(showLoader: false);
        }
      }
    });
    if (_hasEquipmentId) {
      _initLoad();
    }
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }

  Future<void> _initLoad() async {
    await EquipmentCheckSyncService.instance.flushPendingChecks(
      onlyForEquipmentId: widget.equipmentId,
    );
    if (!mounted) return;
    await _fetchEquipmentDetail();
  }

  Future<void> _fetchEquipmentDetail({bool showLoader = true}) async {
    final id = widget.equipmentId?.trim();
    if (id == null || id.isEmpty) return;

    if (showLoader) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final res = GetIt.I.isRegistered<GetTechnicianEquipmentDetail>()
          ? await GetIt.I.get<GetTechnicianEquipmentDetail>()(id)
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .getEquipmentDetail(id);
      if (!mounted) return;
      setState(() {
        _detailData = res.data ?? _detailData;
        _loggedHistory.clear();
        _overrideCondition = null;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      debugPrint('TechEquipmentDetailScreen fetch error: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        if (_detailData == null) {
          _errorMessage = e is HttpException
              ? e.message
              : 'Unable to load equipment details.';
        }
      });
    }
  }

  PoolEquipmentItemModel? get _apiEquipment => _detailData?.equipment;

  String get _resolvedTitle {
    final apiType = _apiEquipment?.type?.trim();
    if (apiType != null && apiType.isNotEmpty) {
      return EquipmentFormatters.resolveTypeLabel(
        apiType,
        widget.equipmentTypes,
        fallback: widget.title,
      );
    }
    return widget.title;
  }

  String get _resolvedMakeModel {
    final eq = _apiEquipment;
    if (eq != null) {
      final joined = [eq.brand, eq.model]
          .whereType<String>()
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .join(' ');
      if (joined.isNotEmpty) return joined;
      return '—';
    }
    return widget.makeModel.trim().isNotEmpty ? widget.makeModel : '—';
  }

  String get _resolvedSerial {
    if (_detailData != null) {
      final s = _apiEquipment?.serialNumber?.trim();
      return (s != null && s.isNotEmpty) ? s : '—';
    }
    return widget.serial.trim().isNotEmpty ? widget.serial : '—';
  }

  String get _resolvedFittedDate {
    if (_detailData != null) {
      return EquipmentFormatters.formatFittedDate(_apiEquipment?.installedDate);
    }
    return widget.fittedDate.trim().isNotEmpty ? widget.fittedDate : '—';
  }

  String get _resolvedWarranty {
    if (_detailData != null) {
      return EquipmentFormatters.formatWarrantyUntil(
        _apiEquipment?.warrantyExpiryDate,
        _apiEquipment?.warrantyStatus,
      );
    }
    return widget.warranty.trim().isNotEmpty ? widget.warranty : '—';
  }

  bool get _isWarrantyExpired {
    if (_detailData != null) {
      return EquipmentFormatters.isWarrantyExpired(
        _apiEquipment?.warrantyStatus,
      );
    }
    return widget.warranty.toLowerCase().contains('expired');
  }

  List<Map<String, dynamic>> _pendingOfflineItemsForEquipment() {
    final id = widget.equipmentId?.trim();
    if (id == null || id.isEmpty) return const [];
    try {
      return GetIt.I
          .get<StorageService>()
          .pendingEquipmentChecks
          .where((item) => item['equipmentId']?.toString().trim() == id)
          .toList()
          .reversed
          .toList();
    } catch (_) {
      return const [];
    }
  }

  EquipmentHistoryIconType _iconTypeForAction(String rawType) {
    final lower = rawType.trim().toLowerCase();
    if (lower == 'fitted' || lower == 'installed' || lower == 'replaced') {
      return EquipmentHistoryIconType.plus;
    }
    if (lower == 'cleaned' ||
        lower == 'clean' ||
        lower == 'serviced' ||
        lower == 'repaired') {
      return EquipmentHistoryIconType.wrench;
    }
    return EquipmentHistoryIconType.check;
  }

  String? _computeAgeAdviceNotice() {
    final eq = _apiEquipment;
    final installedRaw = eq?.installedDate?.trim() ?? '';
    if (installedRaw.isEmpty) return null;
    final installedAt = DateTime.tryParse(installedRaw)?.toLocal();
    if (installedAt == null) return null;

    final now = DateTime.now();
    var months =
        (now.year - installedAt.year) * 12 + (now.month - installedAt.month);
    if (now.day < installedAt.day) months -= 1;
    if (months < 0) months = 0;

    final typeKey = (eq?.type ?? widget.title).trim().toLowerCase();
    final isSaltCell = typeKey == 'chlorinator' ||
        typeKey == 'salt_cell' ||
        typeKey.contains('salt');

    final String ageLabel;
    if (months >= 24) {
      final years = months ~/ 12;
      ageLabel = '$years ${years == 1 ? 'year' : 'years'} old';
    } else {
      ageLabel = '$months ${months == 1 ? 'month' : 'months'} old';
    }

    if (isSaltCell && months >= 12) {
      if (months >= 36) {
        return '$ageLabel. Salt cells typically need replacing around 3 years — inspect cell output and quote a replacement.';
      }
      return '$ageLabel. Cell output drops noticeably after about 3 years — worth quoting a replacement before next season.';
    }
    if (months >= 60) {
      return '$ageLabel. Equipment is nearing typical service life — inspect closely for wear or leaks.';
    }
    return null;
  }

  EquipmentConditionStyle get _resolvedConditionStyle {
    if (_overrideCondition != null) {
      return EquipmentFormatters.resolveCondition(_overrideCondition);
    }
    final pending = _pendingOfflineItemsForEquipment();
    if (pending.isNotEmpty) {
      final pendingCond = pending.first['condition']?.toString();
      if (pendingCond != null && pendingCond.isNotEmpty) {
        return EquipmentFormatters.resolveCondition(pendingCond);
      }
    }
    if (_detailData != null) {
      return EquipmentFormatters.resolveCondition(_apiEquipment?.condition);
    }
    final label = widget.condition.trim();
    if (label.isEmpty) return const EquipmentConditionStyle();
    return EquipmentConditionStyle(
      label: label,
      bgColor: widget.conditionBgColor,
      textColor: widget.conditionTextColor,
    );
  }

  String? get _resolvedAdviceNotice {
    if (_detailData != null) {
      final raw = _apiEquipment?.notes?.trim();
      if (raw != null && raw.isNotEmpty) return raw;
      return _computeAgeAdviceNotice();
    }
    final raw = widget.adviceNotice?.trim();
    return (raw != null && raw.isNotEmpty) ? raw : null;
  }

  String? get _dataPlatePhotoUrl {
    final raw = _detailData?.dataPlatePhotoUrl?.trim();
    return (raw != null && raw.isNotEmpty) ? raw : null;
  }

  EquipmentHistoryItem _mapPendingItem(Map<String, dynamic> item) {
    final rawType = item['type']?.toString() ?? 'checked';
    final title = item['actionLabel']?.toString().trim().isNotEmpty == true
        ? item['actionLabel'].toString().trim()
        : EquipmentFormatters.formatTypeKey(rawType, fallback: 'Checked');
    final readingText = item['readingText']?.toString().trim() ?? '';
    final noteText = item['note']?.toString().trim() ?? '';
    final subtitleParts = <String>[
      'Pending sync',
      if (readingText.isNotEmpty) 'reading $readingText',
      if (noteText.isNotEmpty) noteText,
    ];
    final photoPath = item['photoPath']?.toString().trim();
    return EquipmentHistoryItem(
      iconType: _iconTypeForAction(rawType),
      title: title,
      subtitle: subtitleParts.join(' · '),
      author: item['author']?.toString() ?? 'You',
      localPhotoPath:
          (photoPath != null && photoPath.isNotEmpty) ? photoPath : null,
    );
  }

  List<EquipmentHistoryItem> get _resolvedHistory {
    final pendingItems =
        _pendingOfflineItemsForEquipment().map(_mapPendingItem).toList();
    final List<EquipmentHistoryItem> base;
    if (_detailData != null) {
      final events = _detailData!.history ?? const <EquipmentHistoryEventModel>[];
      base = events.map(_mapHistoryEvent).toList();
    } else {
      base = widget.history;
    }
    if (pendingItems.isEmpty && _loggedHistory.isEmpty) return base;
    return <EquipmentHistoryItem>[...pendingItems, ..._loggedHistory, ...base];
  }

  EquipmentHistoryItem _mapHistoryEvent(EquipmentHistoryEventModel event) {
    final rawType = (event.type ?? '').trim().toLowerCase();
    final iconType = _iconTypeForAction(rawType);
    String eventTitle;
    if (rawType == 'fitted' || rawType == 'installed') {
      eventTitle = rawType == 'installed' ? 'Installed' : 'Fitted';
    } else if (rawType == 'cleaned' ||
        rawType == 'clean' ||
        rawType == 'serviced' ||
        rawType == 'repaired') {
      eventTitle = EquipmentFormatters.formatTypeKey(rawType, fallback: 'Cleaned');
    } else {
      eventTitle = rawType == 'output_checked'
          ? 'Output checked'
          : EquipmentFormatters.formatTypeKey(rawType, fallback: 'Checked');
    }

    final datePart = EquipmentFormatters.formatHistoryDate(event.at);
    final rawReading = event.reading?.trim() ?? '';
    final readingPart = rawReading.isEmpty
        ? ''
        : (rawReading.toLowerCase().startsWith('reading')
            ? rawReading
            : 'reading $rawReading');
    final notePart = event.note?.trim() ?? '';

    final subtitle = [datePart, readingPart, notePart]
        .where((part) => part.isNotEmpty)
        .join(' · ');

    return EquipmentHistoryItem(
      iconType: iconType,
      title: eventTitle,
      subtitle: subtitle.isNotEmpty ? subtitle : '—',
      author: event.by?.trim() ?? '',
      photoUrl: (event.photoUrl?.trim().isNotEmpty == true)
          ? event.photoUrl!.trim()
          : null,
    );
  }

  void _showPhotoPreview(
    String photoSource, {
    required String caption,
    bool isLocalFile = false,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.all(16.w),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      caption,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
            ),
            ClipRRect(
              borderRadius:
                  BorderRadius.vertical(bottom: Radius.circular(16.r)),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: 420.h),
                child: InteractiveViewer(
                  child: isLocalFile
                      ? Image.file(
                          File(photoSource),
                          fit: BoxFit.contain,
                          errorBuilder: (context, _, __) => SizedBox(
                            height: 180.h,
                            child: const Center(
                              child: Text(
                                'Could not load photo.',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ),
                          ),
                        )
                      : Image.network(
                          photoSource,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return SizedBox(
                              height: 220.h,
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, _, __) => SizedBox(
                            height: 180.h,
                            child: const Center(
                              child: Text(
                                'Could not load photo.',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _resolveAuthorName() {
    try {
      final first =
          GetIt.I.get<StorageService>().userInfo?.data?.person?.firstName?.trim();
      if (first != null && first.isNotEmpty) return first;
    } catch (_) {}
    return 'You';
  }

  Future<void> _openLogCheckSheet({bool autoOpenCamera = false}) async {
    final result = await LogEquipmentCheckBottomSheet.show(
      context,
      equipmentId: widget.equipmentId,
      equipmentTitle: _resolvedTitle,
      equipmentType: _apiEquipment?.type,
      initialCondition: _resolvedConditionStyle.label,
      autoOpenCamera: autoOpenCamera,
    );
    if (!mounted || result == null) return;

    if (result.isOfflineQueued) {
      setState(() {
        _overrideCondition = result.condition;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Offline — check and photo kept on device to send when back online.',
            ),
            duration: Duration(seconds: 3),
          ),
        );
      return;
    }

    final subtitleParts = <String>[
      'Today',
      if (result.readingText.isNotEmpty) 'reading ${result.readingText}',
      if (result.notes.isNotEmpty) result.notes,
    ];

    setState(() {
      _overrideCondition = result.condition;
      _loggedHistory.insert(
        0,
        EquipmentHistoryItem(
          iconType: _iconTypeForAction(result.actionType),
          title: result.actionLabel,
          subtitle: subtitleParts.join(' · '),
          author: _resolveAuthorName(),
          localPhotoPath: result.photoPath,
        ),
      );
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Check logged.'),
          duration: Duration(seconds: 2),
        ),
      );

    if (_hasEquipmentId) {
      await _fetchEquipmentDetail(showLoader: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _detailData == null) {
      return const FullScreenLoader();
    }

    final advice = _resolvedAdviceNotice;
    final dataPlateUrl = _dataPlatePhotoUrl;
    final historyItems = _resolvedHistory;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar with back button and screen title
            _buildHeaderBar(context),

            Expanded(
              child: RefreshIndicator(
                onRefresh: _hasEquipmentId
                    ? _fetchEquipmentDetail
                    : () async {},
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_errorMessage != null && _detailData == null)
                        _buildErrorBanner(_errorMessage!),

                      // Equipment Info Card (Make/model, Serial, Fitted, Warranty, Condition)
                      _buildEquipmentInfoCard(),

                      // Data plate photo card when present
                      if (dataPlateUrl != null) ...[
                        20.verticalSpace,
                        _buildSectionHeading('Data plate photo'),
                        12.verticalSpace,
                        _buildDataPlatePhotoCard(dataPlateUrl),
                      ],
                      24.verticalSpace,

                      // "History" Section Title
                      _buildSectionHeading('History'),
                      12.verticalSpace,

                      // History Card
                      _buildHistoryCard(historyItems),
                      16.verticalSpace,

                      // Advice Notice Banner
                      if (advice != null) ...[
                        _buildAdviceBanner(advice),
                        24.verticalSpace,
                      ],

                      // Action Buttons: [Photo] [Work order]
                      _buildActionButtonsRow(),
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

  Widget _buildSectionHeading(String text) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: AppTypography.poppinsFont,
        fontSize: 18.sp,
        fontWeight: FontWeight.w700,
        color: AppColors.darkNavy,
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF0F0),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                color: const Color(0xFF901815),
              ),
            ),
          ),
          TextButton(
            onPressed: _fetchEquipmentDetail,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderBar(BuildContext context) {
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
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 48.w),
            child: Text(
              _resolvedTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 17.5.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.darkNavy,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEquipmentInfoCard() {
    final conditionStyle = _resolvedConditionStyle;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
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
          _buildInfoRow('Make / model', _resolvedMakeModel),
          12.verticalSpace,
          _buildInfoRow('Serial', _resolvedSerial),
          12.verticalSpace,
          _buildInfoRow('Fitted', _resolvedFittedDate),
          12.verticalSpace,
          _buildInfoRow(
            'Warranty',
            _resolvedWarranty,
            valueColor: _isWarrantyExpired ? const Color(0xFFC5221F) : null,
          ),
          12.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Condition',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 14.sp,
                  color: const Color(0xFF7D8A99),
                  fontWeight: FontWeight.w400,
                ),
              ),
              if (conditionStyle.label != null &&
                  conditionStyle.label!.isNotEmpty)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: conditionStyle.bgColor ?? const Color(0xFFE2F6EC),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    conditionStyle.label!,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color:
                          conditionStyle.textColor ?? const Color(0xFF0F7645),
                    ),
                  ),
                )
              else
                Text(
                  '—',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 14.5.sp,
                    color: const Color(0xFF7D8A99),
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 14.sp,
            color: const Color(0xFF7D8A99),
            fontWeight: FontWeight.w400,
          ),
        ),
        12.horizontalSpace,
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 14.5.sp,
              color: valueColor ?? AppColors.darkNavy,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDataPlatePhotoCard(String photoUrl) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () =>
              _showPhotoPreview(photoUrl, caption: '$_resolvedTitle data plate'),
          borderRadius: BorderRadius.circular(16.r),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: Image.network(
              photoUrl,
              height: 160.h,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, _, __) => Padding(
                padding: EdgeInsets.all(16.w),
                child: Row(
                  children: [
                    Icon(
                      Icons.broken_image_outlined,
                      size: 20.w,
                      color: const Color(0xFF7D8A99),
                    ),
                    10.horizontalSpace,
                    Expanded(
                      child: Text(
                        'Unable to load data plate photo',
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 13.sp,
                          color: const Color(0xFF7D8A99),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryCard(List<EquipmentHistoryItem> items) {
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 20.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08102A50),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          'No history events recorded yet.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 13.5.sp,
            color: const Color(0xFF7D8A99),
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isLast = index == items.length - 1;
          return Column(
            children: [
              _buildHistoryItemRow(item),
              if (!isLast)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: const Divider(height: 1, color: Color(0xFFF0F3F7)),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildHistoryItemRow(EquipmentHistoryItem item) {
    Widget iconWidget;
    switch (item.iconType) {
      case EquipmentHistoryIconType.check:
        iconWidget = Container(
          width: 42.w,
          height: 42.w,
          decoration: BoxDecoration(
            color: const Color(0xFFEBF1F8),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Center(
            child: Icon(
              Icons.check_rounded,
              size: 20.w,
              color: AppColors.primaryBlue,
            ),
          ),
        );
        break;
      case EquipmentHistoryIconType.wrench:
        iconWidget = Container(
          width: 42.w,
          height: 42.w,
          decoration: BoxDecoration(
            color: const Color(0xFFEBF1F8),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Center(
            child: SvgPicture.asset(
              AppAssets.icWrench,
              width: 18.w,
              height: 18.w,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryBlue,
                BlendMode.srcIn,
              ),
            ),
          ),
        );
        break;
      case EquipmentHistoryIconType.plus:
        iconWidget = Container(
          width: 42.w,
          height: 42.w,
          decoration: BoxDecoration(
            color: const Color(0xFFEBF1F8),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Center(
            child: Icon(
              Icons.add_rounded,
              size: 20.w,
              color: AppColors.primaryBlue,
            ),
          ),
        );
        break;
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          iconWidget,
          14.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
                3.verticalSpace,
                Text(
                  item.subtitle,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.5.sp,
                    color: const Color(0xFF7D8A99),
                    fontWeight: FontWeight.w400,
                  ),
                ),
                if ((item.photoUrl != null && item.photoUrl!.isNotEmpty) ||
                    (item.localPhotoPath != null &&
                        item.localPhotoPath!.isNotEmpty)) ...[
                  8.verticalSpace,
                  InkWell(
                    onTap: () {
                      final hasLocal = item.localPhotoPath != null &&
                          item.localPhotoPath!.isNotEmpty;
                      _showPhotoPreview(
                        hasLocal ? item.localPhotoPath! : item.photoUrl!,
                        caption: '${item.title} photo',
                        isLocalFile: hasLocal,
                      );
                    },
                    borderRadius: BorderRadius.circular(8.r),
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDF4FE),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.photo_outlined,
                            size: 14.w,
                            color: AppColors.primaryBlue,
                          ),
                          5.horizontalSpace,
                          Text(
                            'View photo',
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (item.author.isNotEmpty) ...[
            8.horizontalSpace,
            Padding(
              padding: EdgeInsets.only(top: 2.h),
              child: Text(
                item.author,
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 12.5.sp,
                  color: const Color(0xFF7D8A99),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAdviceBanner(String notice) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9EE),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFFFECCC), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: SvgPicture.asset(
              AppAssets.icAlert,
              width: 14.w,
              height: 14.w,
              colorFilter: const ColorFilter.mode(
                Color(0xFF8B5A10),
                BlendMode.srcIn,
              ),
            ),
          ),
          8.horizontalSpace,
          Expanded(
            child: Text(
              notice,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.5.sp,
                color: const Color(0xFF7A4D05),
                height: 1.45,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtonsRow() {
    return Row(
      children: [
        // Photo Button (opens Log a check sheet)
        Expanded(
          child: Container(
            height: 50.h,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(25.r),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x08102A50),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _openLogCheckSheet(autoOpenCamera: false),
                borderRadius: BorderRadius.circular(25.r),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.camera_alt_outlined,
                      size: 20.w,
                      color: AppColors.darkNavy,
                    ),
                    8.horizontalSpace,
                    Text(
                      'Photo',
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
          ),
        ),
        14.horizontalSpace,

        // Work order Button
        Expanded(
          child: Container(
            height: 50.h,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(25.r),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x08102A50),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  Navigator.of(context).pushNamed(Routes.newWorkOrder);
                },
                borderRadius: BorderRadius.circular(25.r),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      AppAssets.icWrench,
                      width: 17.w,
                      height: 17.w,
                      colorFilter: const ColorFilter.mode(
                        AppColors.darkNavy,
                        BlendMode.srcIn,
                      ),
                    ),
                    8.horizontalSpace,
                    Text(
                      'Work order',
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
          ),
        ),
      ],
    );
  }
}

enum EquipmentHistoryIconType {
  check,
  wrench,
  plus,
}

class EquipmentHistoryItem {
  final EquipmentHistoryIconType iconType;
  final String title;
  final String subtitle;
  final String author;
  final String? photoUrl;
  final String? localPhotoPath;

  const EquipmentHistoryItem({
    required this.iconType,
    required this.title,
    required this.subtitle,
    required this.author,
    this.photoUrl,
    this.localPhotoPath,
  });
}
