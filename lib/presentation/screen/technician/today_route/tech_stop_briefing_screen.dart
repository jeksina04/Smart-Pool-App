import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_visit_brief_interactor.dart';
import 'package:flutter_skeleton/domain/interactor/technician_visit_start_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_brief_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_detail_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/screen/technician/visit_detail/tech_visit_detail_screen.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';

/// Screen: "T34 · Stop detail — Briefing before job start"
/// Loads brief from GET /api/mob/technician/visits/{id}/brief and calls
/// POST /api/mob/technician/visits/{id}/start on "Start the job".
class TechStopBriefingScreen extends StatefulWidget {
  final String? visitId;
  final String? etag;
  final TechnicianVisitDetailData? visitData;
  final String address;
  final String customerName;
  final String gateCode;
  final String dogStatus;

  const TechStopBriefingScreen({
    super.key,
    this.visitId,
    this.etag,
    this.visitData,
    this.address = '',
    this.customerName = 'Alicia Keys',
    this.gateCode = '#1324',
    this.dogStatus = 'dog in the garden',
  });

  @override
  State<TechStopBriefingScreen> createState() => _TechStopBriefingScreenState();
}

class _TechStopBriefingScreenState extends State<TechStopBriefingScreen> {
  String? _resolvedVisitId;
  String? _etag;
  TechnicianVisitBriefData? _briefData;
  bool _isLoading = false;
  bool _isStartingJob = false;
  String? _pendingStartIdempotencyKey;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _resolvedVisitId = _findVisitId();
    _etag = widget.etag ??
        (_resolvedVisitId != null && _resolvedVisitId!.isNotEmpty
            ? GetIt.I.get<StorageService>().getVisitEtag(_resolvedVisitId!)
            : null);
    if (_resolvedVisitId != null &&
        _resolvedVisitId!.isNotEmpty &&
        widget.visitData != null) {
      GetIt.I.get<StorageService>().saveVisitDetailSession(
            _resolvedVisitId!,
            widget.visitData,
            etag: _etag,
          );
    }
    if (_resolvedVisitId != null && _resolvedVisitId!.isNotEmpty) {
      _fetchBrief();
    }
  }

  String? _findVisitId() {
    final direct = widget.visitId?.trim();
    if (direct != null && direct.isNotEmpty) return direct;

    final name = widget.customerName.trim();
    if (name.isNotEmpty) {
      try {
        return GetIt.I
            .get<StorageService>()
            .todayRoutes
            ?.data
            ?.resolveLinkIds(customerName: name)
            .visitId;
      } catch (_) {}
    }
    return null;
  }

  bool get _hasVisitId =>
      _resolvedVisitId != null && _resolvedVisitId!.trim().isNotEmpty;

  TechnicianRoutesRepo _createRepo() =>
      TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl());

  Future<void> _fetchBrief() async {
    final id = (_resolvedVisitId ?? _findVisitId())?.trim();
    if (id == null || id.isEmpty) return;
    _resolvedVisitId = id;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = GetIt.I.isRegistered<GetTechnicianVisitBrief>()
          ? await GetIt.I.get<GetTechnicianVisitBrief>()(id)
          : await _createRepo().getVisitBrief(id);
      if (!mounted) return;
      setState(() {
        _briefData = res.data;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('TechStopBriefingScreen fetchBrief error: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage =
            e is HttpException ? e.message : 'Unable to load briefing.';
      });
    }
  }

  void _openChecklist() {
    final id = _resolvedVisitId?.trim();
    final session = (id != null && id.isNotEmpty)
        ? GetIt.I.get<StorageService>().getVisitSession(id)
        : null;
    Navigator.of(context).pushNamed(
      Routes.techChecklist,
      arguments: {
        'visitId': _resolvedVisitId,
        'etag': session?.etag ?? _etag,
        'customerName': _customerName,
        'visitData': session?.visitDetail ?? widget.visitData,
        'title': 'Checklist',
      },
    );
  }

  String? _resolveStopId() {
    final id = _resolvedVisitId?.trim();
    final sessionStopId = (id != null && id.isNotEmpty)
        ? GetIt.I.get<StorageService>().getVisitSession(id)?.visitDetail?.stop?.id?.trim()
        : null;
    if (sessionStopId != null && sessionStopId.isNotEmpty) {
      return sessionStopId;
    }
    final widgetStopId = widget.visitData?.stop?.id?.trim();
    if (widgetStopId != null && widgetStopId.isNotEmpty) {
      return widgetStopId;
    }
    try {
      return GetIt.I
          .get<StorageService>()
          .todayRoutes
          ?.data
          ?.resolveLinkIds(
            visitId: id ?? widget.visitId,
            customerName: _customerName,
          )
          .stopId;
    } catch (_) {}
    return null;
  }

  void _openItemsNeeded() {
    final stopId = _resolveStopId();
    final visitId = _resolvedVisitId?.trim();
    Navigator.of(context).pushNamed(
      Routes.shoppingList,
      arguments: {
        if (stopId != null && stopId.isNotEmpty) 'stopId': stopId,
        if (visitId != null && visitId.isNotEmpty) 'visitId': visitId,
        'customerName': _customerName,
      },
    ).then((_) {
      if (mounted && _hasVisitId) {
        _fetchBrief();
      }
    });
  }

  String? _resolveCustomerId() {
    final briefCustomerId = _briefData?.customer?.id?.trim();
    if (briefCustomerId != null && briefCustomerId.isNotEmpty) {
      return briefCustomerId;
    }
    final widgetCustomerId = widget.visitData?.customer?.id?.trim();
    if (widgetCustomerId != null && widgetCustomerId.isNotEmpty) {
      return widgetCustomerId;
    }
    try {
      final data = GetIt.I.get<StorageService>().todayRoutes?.data;
      if (data == null) return null;
      final contractId = data
          .resolveLinkIds(
            visitId: _resolvedVisitId ?? widget.visitId,
            customerName: _customerName,
          )
          .contractId;
      final nameLower = _customerName.trim().toLowerCase();
      for (final c in data.customers ?? const []) {
        if (contractId != null &&
            contractId.isNotEmpty &&
            c.contractId == contractId &&
            (c.customerId?.trim().isNotEmpty ?? false)) {
          return c.customerId!.trim();
        }
        if (nameLower.isNotEmpty &&
            (c.name ?? '').trim().toLowerCase() == nameLower &&
            (c.customerId?.trim().isNotEmpty ?? false)) {
          return c.customerId!.trim();
        }
      }
    } catch (_) {}
    return null;
  }

  void _openLastVisit({
    String? visitId,
    required String visitDate,
    required String technicianName,
  }) {
    TechVisitDetailScreen.open(
      context,
      visitId: visitId ?? _briefData?.lastVisit?.id,
      customerId: _resolveCustomerId(),
      visitDate: visitDate,
      technicianName: technicianName,
    );
  }

  Future<void> _onStartJobPressed() async {
    if (_isStartingJob) return;

    final id = (_resolvedVisitId ?? _findVisitId())?.trim();
    if (id == null || id.isEmpty) {
      _openChecklist();
      return;
    }
    _resolvedVisitId = id;

    _pendingStartIdempotencyKey ??= ApiService.generateUuidV4();
    setState(() {
      _isStartingJob = true;
    });

    try {
      final res = GetIt.I.isRegistered<StartTechnicianVisit>()
          ? await GetIt.I.get<StartTechnicianVisit>()(
              visitId: id,
              idempotencyKey: _pendingStartIdempotencyKey,
            )
          : await _createRepo().startVisit(
              visitId: id,
              idempotencyKey: _pendingStartIdempotencyKey,
            );
      if (!mounted) return;

      _pendingStartIdempotencyKey = null;
      final newEtag = res.etag ?? res.data?.etag;
      if (newEtag != null && newEtag.isNotEmpty) {
        _etag = newEtag;
        GetIt.I.get<StorageService>().setVisitEtag(id, newEtag);
      }

      setState(() {
        _isStartingJob = false;
      });
      _openChecklist();
    } catch (e) {
      debugPrint('TechStopBriefingScreen startVisit error: $e');
      if (!mounted) return;

      final errText = e is HttpException ? e.message : e.toString();
      final lowerErr = errText.toLowerCase();
      final isOffline = e is SocketException ||
          lowerErr.contains('internet not connected') ||
          lowerErr.contains('socketexception');

      if (isOffline) {
        GetIt.I.get<StorageService>().enqueueOfflineAction({
          'type': 'visit_start',
          'visitId': id,
          'idempotencyKey': _pendingStartIdempotencyKey,
          'queuedAt': DateTime.now().toUtc().toIso8601String(),
          'payload': <String, dynamic>{},
        });
        _pendingStartIdempotencyKey = null;
        setState(() {
          _isStartingJob = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Offline: visit start queued for sync.'),
            duration: Duration(seconds: 2),
          ),
        );
        _openChecklist();
        return;
      }

      if (e is ApiException && e.statusCode == 409) {
        _pendingStartIdempotencyKey = null;
        setState(() {
          _isStartingJob = false;
        });
        final codeUpper = (e.code ?? '').toUpperCase();
        final msgUpper = e.message.toUpperCase();
        final isVersionConflict = codeUpper == 'VERSION_CONFLICT' ||
            msgUpper.contains('VERSION_CONFLICT');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.message.isNotEmpty
                  ? e.message
                  : (isVersionConflict
                      ? 'Visit changed on server. Reloading stop detail.'
                      : 'Visit already completed.'),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
        if (isVersionConflict) {
          Navigator.of(context).pop(true);
        }
        return;
      }

      // Retain _pendingStartIdempotencyKey so retrying reuses the exact same key.
      setState(() {
        _isStartingJob = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            errText.isNotEmpty
                ? errText
                : 'Failed to start job. Tap again to retry.',
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  String get _customerName {
    final apiName = _briefData?.customer?.name?.trim();
    if (apiName != null && apiName.isNotEmpty) return apiName;
    return widget.customerName;
  }

  String _formatShortDate(String? rawDate) {
    final trimmed = rawDate?.trim() ?? '';
    if (trimmed.isEmpty) return '';
    final dateOnlyMatch =
        RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(trimmed);
    if (dateOnlyMatch != null) {
      final dt = DateTime(
        int.parse(dateOnlyMatch.group(1)!),
        int.parse(dateOnlyMatch.group(2)!),
        int.parse(dateOnlyMatch.group(3)!),
      );
      return DateFormat('d MMM').format(dt);
    }
    final parsed = DateTime.tryParse(trimmed);
    if (parsed != null) {
      return DateFormat('d MMM').format(parsed.toLocal());
    }
    return trimmed;
  }

  bool _isTodayDate(String? rawDate) {
    final parsed = DateTime.tryParse(rawDate?.trim() ?? '');
    if (parsed == null) return false;
    final local = parsed.toLocal();
    final now = DateTime.now();
    return local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
  }

  String _formatNum(num value) {
    if (value % 1 == 0) return value.toInt().toString();
    return value.toString();
  }

  String _shortParamTag(String? parameter, String? label) {
    final p = (parameter ?? '').trim().toLowerCase();
    switch (p) {
      case 'free_chlorine':
      case 'chlorine':
      case 'fc':
        return 'FC';
      case 'ph':
        return 'pH';
      case 'alkalinity':
      case 'total_alkalinity':
      case 'ta':
        return 'TA';
      case 'calcium_hardness':
      case 'calcium':
      case 'ch':
        return 'CH';
      case 'cyanuric_acid':
      case 'cya':
        return 'CYA';
      case 'salt':
        return 'Salt';
      case 'tds':
        return 'TDS';
      default:
        final l = (label ?? '').trim();
        if (l.isEmpty) return '';
        return l.split(' ').first;
    }
  }

  String _capitalizeWord(String raw) {
    final t = raw.trim().replaceAll('_', ' ');
    if (t.isEmpty) return '';
    return '${t[0].toUpperCase()}${t.substring(1)}';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _briefData == null) {
      return const FullScreenLoader();
    }

    final data = _briefData;
    final trends = data != null ? (data.trends ?? const []) : null;
    final woCustomerNotes = data != null
        ? (data.openWorkOrders ?? const <BriefWorkOrderModel>[])
            .where((w) => w.customerNote?.trim().isNotEmpty == true)
            .toList()
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar with circular back button and Customer name
            _buildHeaderBar(context),

            Expanded(
              child: RefreshIndicator(
                onRefresh: _hasVisitId ? _fetchBrief : () async {},
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_errorMessage != null && data == null)
                        _buildErrorBanner(_errorMessage!),

                      // Static Subtitle: "What is different about this pool today"
                      Text(
                        'What is different about this pool today',
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF7D8A99),
                        ),
                      ),
                      12.verticalSpace,

                      // Trend Cards (hidden when trends is null or empty in API mode)
                      if (data == null && !_hasVisitId) ...[
                        _buildPreviewTrendCard(),
                        16.verticalSpace,
                      ] else if (trends != null && trends.isNotEmpty) ...[
                        for (var i = 0; i < trends.length; i++) ...[
                          _buildApiTrendCard(trends[i]),
                          if (i != trends.length - 1) 12.verticalSpace,
                        ],
                        16.verticalSpace,
                      ],

                      // Info List Card (Open work orders, Truck items, Gate code, Last visit)
                      _buildInfoListSection(context, data),

                      // Account standing banner (hidden when account == null)
                      if (data == null && !_hasVisitId) ...[
                        _buildAccountStandingBanner(inGoodStanding: true),
                        10.verticalSpace,
                      ] else if (data?.account?.inGoodStanding != null) ...[
                        _buildAccountStandingBanner(
                          inGoodStanding: data!.account!.inGoodStanding!,
                        ),
                        10.verticalSpace,
                      ],

                      // Customer notes from openWorkOrders[].customerNote (null -> hide)
                      if (data == null && !_hasVisitId) ...[
                        _buildCustomerNoteBanner(
                          dateLabel: '2 Aug',
                          note:
                              '“Please close the side gate, the dog gets out.”',
                        ),
                        20.verticalSpace,
                      ] else if (woCustomerNotes != null &&
                          woCustomerNotes.isNotEmpty) ...[
                        for (var i = 0; i < woCustomerNotes.length; i++) ...[
                          _buildCustomerNoteBanner(
                            dateLabel: _formatShortDate(
                              woCustomerNotes[i].scheduledDate,
                            ),
                            note: woCustomerNotes[i].customerNote!.trim(),
                          ),
                          if (i != woCustomerNotes.length - 1) 8.verticalSpace,
                        ],
                        20.verticalSpace,
                      ] else ...[
                        10.verticalSpace,
                      ],

                      // Big "Start the job" button (primary blue pill with checkmark)
                      _buildStartJobButton(context),
                      14.verticalSpace,

                      // Static Footer footnote text
                      Center(
                        child: Text(
                          'Everything here came from data already on the phone — no extra taps, no waiting on signal.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 12.sp,
                            color: const Color(0xFF7D8A99),
                            height: 1.4,
                          ),
                        ),
                      ),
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
            onPressed: _fetchBrief,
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
              _customerName,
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

  Widget _buildApiTrendCard(BriefTrendModel trend) {
    final rawLabel = (trend.label?.trim().isNotEmpty == true)
        ? trend.label!.trim()
        : _capitalizeWord(trend.parameter ?? 'Reading');
    final dir = (trend.direction ?? '').trim().toLowerCase();
    String titleText;
    Color pillBg = const Color(0xFFFEF3E2);
    Color pillText = const Color(0xFFB57008);

    if (dir == 'falling' || dir == 'down' || dir == 'decreasing') {
      titleText = '$rawLabel has been drifting down';
    } else if (dir == 'rising' || dir == 'up' || dir == 'increasing') {
      titleText = '$rawLabel has been drifting up';
    } else if (dir == 'stable' || dir == 'steady' || dir == 'flat') {
      titleText = '$rawLabel has been steady';
      pillBg = const Color(0xFFE2F6EC);
      pillText = const Color(0xFF0F7645);
    } else {
      titleText = dir.isNotEmpty ? '$rawLabel ($dir)' : rawLabel;
    }

    final paramTag = _shortParamTag(trend.parameter, trend.label);
    final points = trend.series ?? const <BriefTrendPointModel>[];
    final chips = <String>[];
    var hasToday = false;
    for (final pt in points) {
      final isToday = _isTodayDate(pt.date);
      if (isToday) hasToday = true;
      final dateText = isToday ? 'Today' : _formatShortDate(pt.date);
      final valueText = pt.value != null ? _formatNum(pt.value!) : '?';
      final readingPart =
          paramTag.isNotEmpty ? '$paramTag $valueText' : valueText;
      chips.add(
        dateText.isNotEmpty ? '$dateText · $readingPart' : readingPart,
      );
    }
    if (points.isNotEmpty && !hasToday) {
      final todayReading = paramTag.isNotEmpty ? '$paramTag ?' : '?';
      chips.add('Today · $todayReading');
    }

    final note = trend.note?.trim();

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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  titleText,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
              ),
              if (trend.visits != null) ...[
                8.horizontalSpace,
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: pillBg,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    '${trend.visits} ${trend.visits == 1 ? 'visit' : 'visits'}',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w700,
                      color: pillText,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (chips.isNotEmpty) ...[
            12.verticalSpace,
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: chips.map(_buildHistoryChip).toList(),
            ),
          ],
          if (note != null && note.isNotEmpty) ...[
            14.verticalSpace,
            Text(
              note,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 13.sp,
                color: const Color(0xFF5D6B7C),
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPreviewTrendCard() {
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  'Chlorine has been drifting down',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
              ),
              8.horizontalSpace,
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3E2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  '3 visits',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFB57008),
                  ),
                ),
              ),
            ],
          ),
          12.verticalSpace,
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              _buildHistoryChip('21 Jul · FC 2.8'),
              _buildHistoryChip('28 Jul · FC 2.1'),
              _buildHistoryChip('Today · FC ?'),
            ],
          ),
          14.verticalSpace,
          Text(
            'Down each visit even though the dose was followed. Worth checking the salt cell output before you top up again.',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.sp,
              color: const Color(0xFF5D6B7C),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryChip(String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F3F7),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: AppTypography.poppinsFont,
          fontSize: 11.5.sp,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF5D6B7C),
        ),
      ),
    );
  }

  Widget _buildInfoListSection(
    BuildContext context,
    TechnicianVisitBriefData? data,
  ) {
    if (data == null && !_hasVisitId) {
      return Column(
        children: [
          _buildPreviewInfoListCard(context),
          14.verticalSpace,
        ],
      );
    }
    if (data == null) {
      return const SizedBox.shrink();
    }

    final rowBuilders = <Widget Function(bool isTop, bool isBottom)>[];

    // 1. Open work orders
    for (final wo in data.openWorkOrders ?? const <BriefWorkOrderModel>[]) {
      rowBuilders.add(
        (isTop, isBottom) => _buildWorkOrderBriefRow(
          context,
          wo,
          isTopRounded: isTop,
          isBottomRounded: isBottom,
        ),
      );
    }

    // 2. On your truck for this stop
    final truckItems = data.onYourTruck ?? const <BriefTruckItemModel>[];
    if (truckItems.isNotEmpty) {
      rowBuilders.add(
        (isTop, isBottom) => _buildOnYourTruckBriefRow(
          context,
          truckItems,
          isTopRounded: isTop,
          isBottomRounded: isBottom,
        ),
      );
    }

    // 3. Gate code & access
    final access = data.access;
    final gateRaw = access?.gateCode?.trim() ?? '';
    final notesRaw = access?.accessNotes?.trim() ?? '';
    final hasDogs = access?.dogsOnSite == true;
    if (gateRaw.isNotEmpty || notesRaw.isNotEmpty || hasDogs) {
      final parts = <String>[
        if (gateRaw.isNotEmpty) gateRaw,
        if (hasDogs) 'Dog on site',
        if (notesRaw.isNotEmpty) notesRaw,
      ];
      rowBuilders.add(
        (isTop, isBottom) => _buildInfoRow(
          icon: SvgPicture.asset(
            AppAssets.icLock,
            width: 18.w,
            height: 18.w,
            colorFilter: const ColorFilter.mode(
              AppColors.primaryBlue,
              BlendMode.srcIn,
            ),
          ),
          title: 'Gate code',
          subtitle: parts.join(' · '),
          showChevron: false,
          isTopRounded: isTop,
          isBottomRounded: isBottom,
        ),
      );
    }

    // 4. Last visit (null -> hide)
    final lastVisit = data.lastVisit;
    if (lastVisit != null) {
      rowBuilders.add(
        (isTop, isBottom) => _buildLastVisitBriefRow(
          context,
          lastVisit,
          isTopRounded: isTop,
          isBottomRounded: isBottom,
        ),
      );
    }

    if (rowBuilders.isEmpty) {
      return const SizedBox.shrink();
    }

    final children = <Widget>[];
    for (var i = 0; i < rowBuilders.length; i++) {
      if (i > 0) {
        children.add(
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: const Divider(height: 1, color: Color(0xFFF0F3F7)),
          ),
        );
      }
      children.add(rowBuilders[i](i == 0, i == rowBuilders.length - 1));
    }

    return Column(
      children: [
        Container(
          width: double.infinity,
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
          child: Column(children: children),
        ),
        14.verticalSpace,
      ],
    );
  }

  Widget _buildWorkOrderBriefRow(
    BuildContext context,
    BriefWorkOrderModel wo, {
    required bool isTopRounded,
    required bool isBottomRounded,
  }) {
    final titleText = wo.title?.trim() ?? 'Work order';
    final statusText = _capitalizeWord(wo.status ?? '');
    final dateText = _formatShortDate(wo.scheduledDate);
    final meta = [statusText, dateText].where((s) => s.isNotEmpty).join(' ');
    final subtitle = meta.isNotEmpty ? '$titleText —\n$meta' : titleText;

    return _buildInfoRow(
      icon: SvgPicture.asset(
        AppAssets.icWrench,
        width: 18.w,
        height: 18.w,
        colorFilter: const ColorFilter.mode(
          AppColors.primaryBlue,
          BlendMode.srcIn,
        ),
      ),
      title: 'Open work order',
      subtitle: subtitle,
      badge: wo.doToday == true
          ? Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF4FF),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                'Do today',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryBlue,
                ),
              ),
            )
          : null,
      showChevron: true,
      isTopRounded: isTopRounded,
      isBottomRounded: isBottomRounded,
      onTap: () {
        Navigator.of(context).pushNamed(
          Routes.techWorkOrderDetail,
          arguments: {
            'workOrderId': wo.id,
            'orderNumber':
                (wo.number?.trim().isNotEmpty == true) ? wo.number!.trim() : 'WO',
            'customer': _customerName,
            'type': (wo.type?.trim().isNotEmpty == true)
                ? _capitalizeWord(wo.type!)
                : 'Repair',
            'status': statusText.isNotEmpty ? statusText : 'Approved',
            'dueDate': dateText.isNotEmpty ? dateText : 'Scheduled',
            'scopeOfWork': titleText,
            'customerNote': wo.customerNote,
          },
        );
      },
    );
  }

  Widget _buildOnYourTruckBriefRow(
    BuildContext context,
    List<BriefTruckItemModel> items, {
    required bool isTopRounded,
    required bool isBottomRounded,
  }) {
    final subtitle = items.map((item) {
      final name = item.name?.trim() ?? 'Item';
      if (item.quantity != null) {
        return '$name ×${_formatNum(item.quantity!)}';
      }
      return name;
    }).join(', ');

    final rawStatus = items
        .map((e) => e.status?.trim() ?? '')
        .firstWhere((s) => s.isNotEmpty, orElse: () => '');
    final statusLabel = rawStatus.isNotEmpty ? _capitalizeWord(rawStatus) : '';
    final isLoaded = rawStatus.toLowerCase() == 'loaded';

    return _buildInfoRow(
      icon: SvgPicture.asset(
        AppAssets.icShoppingList,
        width: 20.w,
        height: 20.w,
        colorFilter: const ColorFilter.mode(
          AppColors.primaryBlue,
          BlendMode.srcIn,
        ),
      ),
      title: 'On your truck for this stop',
      subtitle: subtitle,
      badge: statusLabel.isNotEmpty
          ? Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color:
                    isLoaded ? const Color(0xFFE2F6EC) : const Color(0xFFFEF3E2),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                statusLabel,
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w700,
                  color:
                      isLoaded ? const Color(0xFF0F7645) : const Color(0xFFB57008),
                ),
              ),
            )
          : null,
      showChevron: true,
      isTopRounded: isTopRounded,
      isBottomRounded: isBottomRounded,
      onTap: _openItemsNeeded,
    );
  }

  Widget _buildLastVisitBriefRow(
    BuildContext context,
    BriefLastVisitModel lastVisit, {
    required bool isTopRounded,
    required bool isBottomRounded,
  }) {
    final datePart = _formatShortDate(lastVisit.date);
    final techPart = lastVisit.technicianName?.trim() ?? '';
    final tasksPart = (lastVisit.tasksCompleted != null &&
            lastVisit.tasksTotal != null)
        ? '${lastVisit.tasksCompleted}/${lastVisit.tasksTotal} tasks'
        : '';
    final photosPart =
        lastVisit.photos != null ? '${lastVisit.photos} photos' : '';

    final subtitle = [datePart, techPart, tasksPart, photosPart]
        .where((s) => s.isNotEmpty)
        .join(' · ');

    return _buildInfoRow(
      icon: Icon(
        Icons.access_time_rounded,
        size: 20.w,
        color: AppColors.primaryBlue,
      ),
      title: 'Last visit',
      subtitle: subtitle.isNotEmpty ? subtitle : '—',
      showChevron: true,
      isTopRounded: isTopRounded,
      isBottomRounded: isBottomRounded,
      onTap: () => _openLastVisit(
        visitId: lastVisit.id,
        visitDate: datePart.isNotEmpty ? datePart : 'Last visit',
        technicianName: techPart.isNotEmpty ? techPart : 'Technician',
      ),
    );
  }

  Widget _buildPreviewInfoListCard(BuildContext context) {
    return Container(
      width: double.infinity,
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
        children: [
          _buildInfoRow(
            icon: SvgPicture.asset(
              AppAssets.icWrench,
              width: 18.w,
              height: 18.w,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryBlue,
                BlendMode.srcIn,
              ),
            ),
            title: 'Open work order',
            subtitle: 'Salt cell service —\napproved 1 Aug',
            badge: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF4FF),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                'Do today',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryBlue,
                ),
              ),
            ),
            showChevron: true,
            isTopRounded: true,
            onTap: () {
              Navigator.of(context).pushNamed(Routes.techWorkOrderDetail);
            },
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: const Divider(height: 1, color: Color(0xFFF0F3F7)),
          ),
          _buildInfoRow(
            icon: SvgPicture.asset(
              AppAssets.icShoppingList,
              width: 20.w,
              height: 20.w,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryBlue,
                BlendMode.srcIn,
              ),
            ),
            title: 'On your truck for this stop',
            subtitle: 'Salt ×1 · cal-hypo 1 lb',
            badge: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: const Color(0xFFE2F6EC),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                'Loaded',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F7645),
                ),
              ),
            ),
            showChevron: true,
            onTap: _openItemsNeeded,
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: const Divider(height: 1, color: Color(0xFFF0F3F7)),
          ),
          _buildInfoRow(
            icon: SvgPicture.asset(
              AppAssets.icLock,
              width: 18.w,
              height: 18.w,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryBlue,
                BlendMode.srcIn,
              ),
            ),
            title: 'Gate code',
            subtitle: '${widget.gateCode} · ${widget.dogStatus}',
            showChevron: false,
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: const Divider(height: 1, color: Color(0xFFF0F3F7)),
          ),
          _buildInfoRow(
            icon: Icon(
              Icons.access_time_rounded,
              size: 20.w,
              color: AppColors.primaryBlue,
            ),
            title: 'Last visit',
            subtitle: '28 Jul · Ray · 7/7 tasks · 4 photos',
            showChevron: true,
            isBottomRounded: true,
            onTap: () => _openLastVisit(
              visitDate: '28 Jul',
              technicianName: 'Ray Delgado',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required Widget icon,
    required String title,
    required String subtitle,
    Widget? badge,
    bool showChevron = false,
    bool isTopRounded = false,
    bool isBottomRounded = false,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.vertical(
          top: isTopRounded ? Radius.circular(20.r) : Radius.zero,
          bottom: isBottomRounded ? Radius.circular(20.r) : Radius.zero,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 42.w,
                height: 42.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDF4FE),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Center(child: icon),
              ),
              14.horizontalSpace,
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
                    3.verticalSpace,
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 12.5.sp,
                        color: const Color(0xFF7D8A99),
                        fontWeight: FontWeight.w400,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              8.horizontalSpace,
              if (badge != null) ...[
                badge,
                6.horizontalSpace,
              ],
              if (showChevron)
                Icon(
                  Icons.chevron_right_rounded,
                  size: 22.w,
                  color: const Color(0xFF9AA5B5),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccountStandingBanner({required bool inGoodStanding}) {
    if (inGoodStanding) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: const Color(0xFFEEF4FF),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 2.h),
              child: Icon(
                Icons.check_rounded,
                size: 16.w,
                color: AppColors.primaryBlue,
              ),
            ),
            8.horizontalSpace,
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.5.sp,
                    color: AppColors.primaryBlue,
                    height: 1.4,
                  ),
                  children: const [
                    TextSpan(
                      text: 'Account is in good standing. ',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    TextSpan(
                      text: 'Nothing to collect, and no reason to skip.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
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
              'Balance overdue — tell the office',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF7A4D05),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerNoteBanner({
    required String dateLabel,
    required String note,
  }) {
    final prefix = dateLabel.isNotEmpty
        ? 'Customer note ($dateLabel): '
        : 'Customer note: ';
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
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
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 12.5.sp,
                  color: const Color(0xFF7A4D05),
                  height: 1.4,
                ),
                children: [
                  TextSpan(
                    text: prefix,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  TextSpan(text: note),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartJobButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: ElevatedButton(
        onPressed: _isStartingJob ? null : _onStartJobPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          disabledBackgroundColor: AppColors.primaryBlue.withValues(alpha: 0.7),
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26.r),
          ),
        ),
        child: _isStartingJob
            ? SizedBox(
                width: 20.w,
                height: 20.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_rounded,
                    size: 20.w,
                    color: AppColors.white,
                  ),
                  8.horizontalSpace,
                  Text(
                    'Start the job',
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
