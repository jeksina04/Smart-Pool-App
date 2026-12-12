import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_visit_complete_interactor.dart';
import 'package:flutter_skeleton/domain/interactor/technician_visit_detail_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_complete_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_detail_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/screen/technician/today_route/services/visit_media_upload_service.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/presentation/service/toast.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';

/// Screen: "T19 · Complete stop / Complete job"
/// Reads already-loaded Stop detail (GET /api/mob/technician/visits/{id}) +
/// active TechnicianVisitSession and phone upload queue:
/// - Checklist: `requiredDone / requiredTotal`
/// - Readings: "Recorded" when every required reading has a value
/// - Photos: `count taken` (`media[]` from Stop detail or phone queue)
/// - Signature: "Signed" / "Skipped" / "Not signed"
/// - "email the service report + photos to `firstName`"
/// - Required note field
class TechCompleteJobScreen extends StatefulWidget {
  final String customerName;
  final String? visitId;
  final String? etag;
  final TechnicianVisitDetailData? visitData;
  final String? signatureStorageKey;
  final String? signatureName;
  final bool? signatureSkipped;

  const TechCompleteJobScreen({
    super.key,
    this.customerName = 'Alicia',
    this.visitId,
    this.etag,
    this.visitData,
    this.signatureStorageKey,
    this.signatureName,
    this.signatureSkipped,
  });

  @override
  State<TechCompleteJobScreen> createState() => _TechCompleteJobScreenState();
}

class _TechCompleteJobScreenState extends State<TechCompleteJobScreen> {
  final TextEditingController _noteController = TextEditingController();
  final VisitMediaUploadService _uploadService = VisitMediaUploadService.instance;

  TechnicianVisitDetailData? _visitDetail;
  String? _etag;
  bool _isLoadingDetail = false;
  bool _isSubmitting = false;
  String? _pendingCompleteIdempotencyKey;
  String? _lastSubmittedNote;

  static const Map<String, String> _reportEmailReasonMessages = {
    'technician_turned_off': 'Report email skipped (turned off).',
    'auto_send_off': 'Report email skipped (auto-send is off).',
    'template_disabled': 'Report email skipped (template disabled).',
    'customer_preference': 'Report email skipped (customer preference).',
    'no_email': 'Report email skipped (no customer email).',
  };

  String get _effectiveVisitId =>
      widget.visitId?.trim().isNotEmpty == true
          ? widget.visitId!.trim()
          : (widget.visitData?.id?.trim() ??
              _visitDetail?.id?.trim() ??
              '');

  TechnicianVisitSession? get _visitSession {
    final id = _effectiveVisitId;
    if (id.isEmpty || !GetIt.I.isRegistered<StorageService>()) return null;
    return GetIt.I.get<StorageService>().getVisitSession(id);
  }

  TechnicianVisitDetailData? get _resolvedVisitDetail =>
      _visitSession?.visitDetail ?? _visitDetail ?? widget.visitData;

  String get _resolvedFullCustomerName {
    final fromVisit = _resolvedVisitDetail?.customer?.name?.trim();
    if (fromVisit != null && fromVisit.isNotEmpty) return fromVisit;
    final direct = widget.customerName.trim();
    if (direct.isNotEmpty) return direct;
    return 'Alicia';
  }

  String get _customerFirstName {
    final full = _resolvedFullCustomerName.trim();
    if (full.isEmpty) return 'Customer';
    return full.split(RegExp(r'\s+')).first;
  }

  // --- Overview Row Computations from Stop detail + Session ---

  ({String label, bool isComplete}) get _checklistStatus {
    final checklist = _resolvedVisitDetail?.checklist;
    if (checklist == null) {
      return (label: '—', isComplete: false);
    }
    int? reqDone = checklist.requiredDone;
    int? reqTotal = checklist.requiredTotal;

    if (reqDone == null || reqTotal == null) {
      final items = checklist.items ?? const <VisitChecklistItemModel>[];
      final requiredItems =
          items.where((e) => e.requiredField == true).toList();
      final target = requiredItems.isNotEmpty ? requiredItems : items;
      reqTotal = target.length;
      reqDone = target.where((e) => e.done == true).length;
    }

    final done = reqDone.clamp(0, reqTotal);
    final complete = reqTotal > 0 ? done >= reqTotal : false;
    return (label: '$done / $reqTotal', isComplete: complete);
  }

  ({String label, bool isComplete}) get _readingsStatus {
    final detail = _resolvedVisitDetail;
    final sessionValues =
        _visitSession?.readingValues ?? const <String, double>{};
    final readings = detail?.readings ?? const <VisitReadingModel>[];

    if (readings.isEmpty) {
      return sessionValues.isNotEmpty
          ? (label: 'Recorded', isComplete: true)
          : (label: 'Pending', isComplete: false);
    }

    final requiredReadings =
        readings.where((r) => r.requiredField == true).toList();
    final targetReadings =
        requiredReadings.isNotEmpty ? requiredReadings : readings;

    var recordedCount = 0;
    for (final r in targetReadings) {
      final code = r.code?.trim() ?? '';
      final typedVal = code.isNotEmpty ? sessionValues[code] : null;
      if (typedVal != null || r.value != null) {
        recordedCount++;
      }
    }

    if (recordedCount >= targetReadings.length && targetReadings.isNotEmpty) {
      return (label: 'Recorded', isComplete: true);
    }
    return (
      label: '$recordedCount / ${targetReadings.length}',
      isComplete: false,
    );
  }

  int get _photoCount {
    final detailMedia = _resolvedVisitDetail?.media ?? const [];
    var stopDetailPhotoCount = 0;
    for (final raw in detailMedia) {
      if (raw is Map) {
        final kind = raw['kind']?.toString().trim().toLowerCase() ?? 'photo';
        if (kind == 'photo') {
          stopDetailPhotoCount++;
        }
      } else {
        stopDetailPhotoCount++;
      }
    }

    final sessionUploadedCount = _visitSession?.uploadedPhotoCount ?? 0;
    final serverCount = math.max(stopDetailPhotoCount, sessionUploadedCount);

    final id = _effectiveVisitId;
    final queuedCount = id.isEmpty
        ? 0
        : _uploadService
            .getPendingItemsForVisit(id)
            .where((e) => e.isPhoto)
            .length;

    return serverCount + queuedCount;
  }

  ({String label, Color bg, Color fg}) get _signatureBadge {
    final session = _visitSession;
    final sessionKey = session?.signatureStorageKey?.trim() ?? '';
    final widgetKey = widget.signatureStorageKey?.trim() ?? '';

    final bool hasLocalSignature = session != null &&
            (sessionKey.isNotEmpty || session.signatureSkipped)
        ? (!session.signatureSkipped && sessionKey.isNotEmpty)
        : (widget.signatureSkipped != true && widgetKey.isNotEmpty);

    if (hasLocalSignature || _resolvedVisitDetail?.signature?.captured == true) {
      return (
        label: 'Signed',
        bg: const Color(0xFFE2F6EC),
        fg: const Color(0xFF0F7645),
      );
    }

    final isSkipped =
        session?.signatureSkipped == true || widget.signatureSkipped == true;
    if (isSkipped) {
      return (
        label: 'Skipped',
        bg: const Color(0xFFF0F3F7),
        fg: const Color(0xFF5D6B7C),
      );
    }

    return (
      label: 'Not signed',
      bg: AppColors.statusHighBg,
      fg: AppColors.statusHighText,
    );
  }

  Map<String, dynamic> get _routeArgs => <String, dynamic>{
        'visitId': _effectiveVisitId,
        'etag': _etag ?? widget.etag ?? _visitSession?.etag,
        'customerName': _resolvedFullCustomerName,
        'visitData': _resolvedVisitDetail,
      };

  @override
  void initState() {
    super.initState();
    _uploadService.queueVersion.addListener(_onQueueChanged);
    _initVisitDetail();
    _noteController.addListener(_onNoteChanged);
  }

  void _initVisitDetail() {
    final id = _effectiveVisitId;
    StorageService? storage;
    if (GetIt.I.isRegistered<StorageService>()) {
      storage = GetIt.I.get<StorageService>();
    }

    if (id.isNotEmpty && storage != null) {
      final existingSession = storage.getVisitSession(id);
      if (existingSession?.visitDetail != null) {
        _visitDetail = existingSession!.visitDetail;
        _etag = existingSession.etag ?? widget.etag ?? storage.getVisitEtag(id);
      } else if (widget.visitData != null) {
        final session = storage.saveVisitDetailSession(
          id,
          widget.visitData,
          etag: widget.etag,
        );
        _visitDetail = session.visitDetail;
        _etag = session.etag ?? widget.etag ?? storage.getVisitEtag(id);
      } else {
        _visitDetail = existingSession?.visitDetail;
        _etag = existingSession?.etag ?? widget.etag ?? storage.getVisitEtag(id);
      }

      final savedNote = storage.getVisitSession(id)?.completionNote;
      if (savedNote != null && savedNote.isNotEmpty) {
        _noteController.text = savedNote;
      }
    } else {
      _visitDetail = widget.visitData;
      _etag = widget.etag ?? widget.visitData?.etag;
    }

    if (_visitDetail == null && id.isNotEmpty) {
      _reloadVisitDetail();
    }
  }

  void _onNoteChanged() {
    final id = _effectiveVisitId;
    if (id.isEmpty || !GetIt.I.isRegistered<StorageService>()) return;
    GetIt.I.get<StorageService>().getOrCreateVisitSession(id).completionNote =
        _noteController.text;
  }

  void _onQueueChanged() {
    if (mounted) setState(() {});
  }

  Future<TechnicianVisitDetailResModel> _fetchVisitDetail(String id) {
    if (GetIt.I.isRegistered<GetTechnicianVisitDetail>()) {
      return GetIt.I.get<GetTechnicianVisitDetail>()(id);
    }
    return TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
        .getVisitDetail(id);
  }

  Future<void> _reloadVisitDetail() async {
    final id = _effectiveVisitId;
    if (id.isEmpty) return;
    setState(() => _isLoadingDetail = true);
    try {
      final res = await _fetchVisitDetail(id);
      if (!mounted) return;
      final session = GetIt.I.isRegistered<StorageService>()
          ? GetIt.I.get<StorageService>().getVisitSession(id)
          : null;
      setState(() {
        _visitDetail = res.data ?? session?.visitDetail ?? _visitDetail;
        _etag = res.etag ?? res.data?.etag ?? session?.etag ?? _etag;
        _isLoadingDetail = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingDetail = false);
      if (_visitDetail == null && e is ApiException) {
        _showToast(e.message, isError: true);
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

  Future<void> _openOverviewRoute(
    String routeName, {
    Map<String, dynamic>? extraArgs,
  }) async {
    if (_isSubmitting) return;
    await Navigator.of(context).pushNamed(
      routeName,
      arguments: <String, dynamic>{
        ..._routeArgs,
        if (extraArgs != null) ...extraArgs,
      },
    );
    if (!mounted) return;
    setState(() {
      final session = _visitSession;
      if (session?.visitDetail != null) {
        _visitDetail = session!.visitDetail;
      }
      if (session?.etag?.isNotEmpty == true) {
        _etag = session!.etag;
      }
    });
  }

  Future<CompleteVisitResModel> _submitCompleteRequest({
    required String visitId,
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) {
    if (GetIt.I.isRegistered<CompleteTechnicianVisit>()) {
      return GetIt.I.get<CompleteTechnicianVisit>()(
        visitId: visitId,
        body: body,
        idempotencyKey: idempotencyKey,
      );
    }
    return TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl()).completeVisit(
      visitId: visitId,
      body: body,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<VisitReportEmailSendResModel> _emailVisitReportRequest({
    required String visitId,
    List<String>? to,
    String? idempotencyKey,
  }) {
    if (GetIt.I.isRegistered<EmailTechnicianVisitReport>()) {
      return GetIt.I.get<EmailTechnicianVisitReport>()(
        visitId: visitId,
        to: to,
        idempotencyKey: idempotencyKey,
      );
    }
    return TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
        .emailVisitReport(
      visitId: visitId,
      to: to,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<({String message, bool isError})> _sendReportEmailAfterComplete(
    String visitId,
    CompleteVisitData? completeData,
  ) async {
    final onTheWaySuffix =
        completeData?.onTheWaySent == true ? ' Next customer texted on the way.' : '';
    try {
      final emailRes = await _emailVisitReportRequest(
        visitId: visitId,
        idempotencyKey: ApiService.generateUuidV4(),
      );
      if (emailRes.success == false) {
        throw ApiException(
          emailRes.message ?? 'Unable to email service report.',
          code: emailRes.errorCode,
          details: emailRes.errorDetails,
        );
      }

      final emailData = emailRes.data;
      final explicitError = emailData?.error?.trim();
      if (explicitError != null && explicitError.isNotEmpty) {
        return (message: '$explicitError$onTheWaySuffix', isError: true);
      }

      final skipReason = emailData?.skipReason?.trim();
      if (skipReason != null && skipReason.isNotEmpty) {
        final msg = _reportEmailReasonMessages[skipReason] ??
            'Report email skipped ($skipReason).';
        return (message: '$msg$onTheWaySuffix', isError: false);
      }

      final serverMsg = emailData?.message?.trim();
      if (serverMsg != null && serverMsg.isNotEmpty) {
        return (message: '$serverMsg$onTheWaySuffix', isError: false);
      }

      if (emailData != null && emailData.to.isNotEmpty) {
        return (
          message: 'Report emailed to ${emailData.to.join(', ')}.$onTheWaySuffix',
          isError: false,
        );
      }

      return (
        message: _buildCompletionToastMessage(completeData),
        isError: false,
      );
    } catch (e) {
      if (e is ApiException) {
        final codeUpper = (e.code ?? '').trim().toUpperCase();
        if (codeUpper == 'VISIT_NOT_COMPLETED' || e.statusCode == 409) {
          return (
            message: e.message.isNotEmpty
                ? '${e.message}$onTheWaySuffix'
                : 'Visit must be completed before emailing report.$onTheWaySuffix',
            isError: true,
          );
        }
        if (codeUpper == 'VALIDATION_ERROR' || e.statusCode == 422) {
          return (
            message: e.message.isNotEmpty
                ? '${e.message}$onTheWaySuffix'
                : 'One or more recipient email addresses are invalid.$onTheWaySuffix',
            isError: true,
          );
        }
      }
      return (
        message: _buildCompletionToastMessage(completeData),
        isError: false,
      );
    }
  }

  Map<String, dynamic> _buildCompleteBody(String note) {
    final detail = _resolvedVisitDetail;
    final session = _visitSession;
    final sessionValues = session?.readingValues ?? const <String, double>{};

    final readings = <Map<String, dynamic>>[];
    final addedCodes = <String>{};
    for (final r in detail?.readings ?? const <VisitReadingModel>[]) {
      final code = r.code?.trim() ?? '';
      if (code.isEmpty) continue;
      final val = sessionValues[code] ?? r.value;
      if (val == null) continue;
      final unit = r.unit?.trim();
      readings.add(<String, dynamic>{
        'parameterCode': code,
        'value': val,
        if (unit != null && unit.isNotEmpty) 'unit': unit,
      });
      addedCodes.add(code);
    }
    sessionValues.forEach((code, val) {
      final trimmed = code.trim();
      if (trimmed.isNotEmpty && !addedCodes.contains(trimmed)) {
        readings.add(<String, dynamic>{
          'parameterCode': trimmed,
          'value': val,
        });
      }
    });

    final checklistItems = <Map<String, dynamic>>[];
    for (final item
        in detail?.checklist?.items ?? const <VisitChecklistItemModel>[]) {
      final id = item.id?.trim() ?? '';
      if (id.isEmpty) continue;
      final mediaId = (item.mediaId?.trim().isNotEmpty == true)
          ? item.mediaId!.trim()
          : (session?.checklistPhotoMediaIds[id]?.trim() ?? '');
      final skipReason = item.skipReason?.trim() ?? '';
      checklistItems.add(<String, dynamic>{
        'id': id,
        'done': item.done == true,
        if (item.skipped == true) 'skipped': true,
        if (skipReason.isNotEmpty) 'skipReason': skipReason,
        if (mediaId.isNotEmpty) 'mediaId': mediaId,
      });
    }

    final chemicals = session?.chemicalsUsed ?? const <Map<String, dynamic>>[];

    Map<String, dynamic>? signature = session?.toSignaturePayload();
    if (signature == null && widget.signatureSkipped != true) {
      final fallbackKey = widget.signatureStorageKey?.trim() ?? '';
      if (fallbackKey.isNotEmpty) {
        final fallbackName = widget.signatureName?.trim() ?? '';
        signature = <String, dynamic>{
          'storageKey': fallbackKey,
          if (fallbackName.isNotEmpty) 'name': fallbackName,
        };
      }
    }

    return <String, dynamic>{
      if (checklistItems.isNotEmpty) 'checklistItems': checklistItems,
      if (readings.isNotEmpty) 'readings': readings,
      if (chemicals.isNotEmpty) 'chemicals': chemicals,
      if (signature != null) 'signature': signature,
      'note': note,
      'emailReport': true,
      'onTheWayToNext': const <String, dynamic>{'etaMinutes': 15},
    };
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

  void _queueVisitOffline({
    required String visitId,
    required Map<String, dynamic> body,
    required String idempotencyKey,
  }) {
    if (GetIt.I.isRegistered<StorageService>()) {
      GetIt.I.get<StorageService>().enqueueOfflineAction(<String, dynamic>{
        'entityType': 'visit',
        'type': 'visit_complete',
        'visitId': visitId,
        'idempotencyKey': idempotencyKey,
        'queuedAt': DateTime.now().toUtc().toIso8601String(),
        'body': body,
        'payload': body,
      });
      _visitSession?.completionNote = null;
    }
    _pendingCompleteIdempotencyKey = null;
    _lastSubmittedNote = null;
    if (mounted) {
      setState(() => _isSubmitting = false);
      _showToast(
        'No connection — completion queued. Sync now will send it and email the report.',
        isError: false,
      );
      _navigateToDashboard();
    }
  }

  String _buildCompletionToastMessage(CompleteVisitData? data) {
    final report = data?.reportEmail;
    String base;
    if (report != null && report.willEmail && report.to.isNotEmpty) {
      base = 'Report emailed to ${report.to.join(', ')}.';
    } else if (report != null && !report.willEmail) {
      final reason = report.reason?.trim() ?? '';
      base = _reportEmailReasonMessages[reason] ??
          (reason.isNotEmpty
              ? 'Report email not sent ($reason).'
              : 'Report email not sent.');
    } else {
      base = 'Visit completed.';
    }

    if (data?.onTheWaySent == true) {
      return '$base Next customer texted on the way.';
    }
    return base;
  }

  void _navigateToDashboard() {
    _visitSession?.completionNote = null;
    Navigator.of(context).pushNamedAndRemoveUntil(
      Routes.technicianDashboard,
      (route) => false,
    );
  }

  Future<void> _onCompletePressed() async {
    if (_isSubmitting) return;

    final note = _noteController.text.trim();
    if (note.isEmpty) {
      _showToast(
        'Please enter a note about this job before completing.',
        isError: true,
      );
      return;
    }

    final visitId = _effectiveVisitId;
    if (visitId.isEmpty) {
      _showToast('Visit ID is missing for this stop.', isError: true);
      return;
    }

    if (_lastSubmittedNote != note || _pendingCompleteIdempotencyKey == null) {
      _lastSubmittedNote = note;
      _pendingCompleteIdempotencyKey = ApiService.generateUuidV4();
    }
    final idempotencyKey = _pendingCompleteIdempotencyKey!;
    final body = _buildCompleteBody(note);

    setState(() => _isSubmitting = true);

    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (!connectivity.any((r) => r != ConnectivityResult.none)) {
        _queueVisitOffline(
          visitId: visitId,
          body: body,
          idempotencyKey: idempotencyKey,
        );
        return;
      }

      final res = await _submitCompleteRequest(
        visitId: visitId,
        body: body,
        idempotencyKey: idempotencyKey,
      );
      if (!mounted) return;

      if (res.success == false) {
        throw ApiException(
          res.message ?? 'Unable to complete visit.',
          code: res.errorCode,
          details: res.errorDetails,
        );
      }

      _pendingCompleteIdempotencyKey = null;
      _lastSubmittedNote = null;

      final feedback = await _sendReportEmailAfterComplete(visitId, res.data);
      if (!mounted) return;

      setState(() => _isSubmitting = false);
      _showToast(feedback.message, isError: feedback.isError);
      _navigateToDashboard();
    } catch (e) {
      if (!mounted) return;

      if (_isOfflineError(e)) {
        _queueVisitOffline(
          visitId: visitId,
          body: body,
          idempotencyKey: idempotencyKey,
        );
        return;
      }

      setState(() => _isSubmitting = false);

      if (e is ApiException) {
        final codeUpper = (e.code ?? '').trim().toUpperCase();
        if (codeUpper == 'USE_WORK_ORDER') {
          _pendingCompleteIdempotencyKey = null;
          _showToast(
            e.message.isNotEmpty
                ? e.message
                : 'Complete this work-order stop from Work Orders (Mark complete).',
            isError: true,
          );
          return;
        }
        if (codeUpper == 'VISIT_COMPLETED' || e.statusCode == 409) {
          _pendingCompleteIdempotencyKey = null;
          _showToast(
            e.message.isNotEmpty
                ? e.message
                : 'This visit is already complete.',
            isError: false,
          );
          _navigateToDashboard();
          return;
        }
        if (codeUpper == 'VALIDATION_ERROR' || e.statusCode == 422) {
          _pendingCompleteIdempotencyKey = null;
          _showToast(
            e.message.isNotEmpty
                ? e.message
                : 'Please enter a note about this job before completing.',
            isError: true,
          );
          return;
        }
        _showToast(
          e.message.isNotEmpty ? e.message : 'Unable to complete visit.',
          isError: true,
        );
        return;
      }

      _showToast('Unable to complete visit. Please try again.', isError: true);
    }
  }

  @override
  void dispose() {
    _uploadService.queueVersion.removeListener(_onQueueChanged);
    _noteController.removeListener(_onNoteChanged);
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Header Bar
            _buildHeaderBar(),
            if (_isLoadingDetail)
              const LinearProgressIndicator(
                minHeight: 2,
                color: AppColors.primaryBlue,
                backgroundColor: Color(0xFFEEF4FF),
              ),

            Expanded(
              child: RefreshIndicator(
                color: AppColors.primaryBlue,
                onRefresh: _reloadVisitDetail,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Card 1: Completed Tasks Checklist, Readings, Photos, Signature
                      _buildOverviewCard(),
                      16.verticalSpace,

                      // Card 2: On complete, the system will
                      _buildSystemActionsCard(),
                      20.verticalSpace,

                      // "Note about this job *" Section Header
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 16.5.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkNavy,
                          ),
                          children: const [
                            TextSpan(text: 'Note about this job '),
                            TextSpan(
                              text: '*',
                              style: TextStyle(
                                color: Color(0xFFE53935),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      12.verticalSpace,

                      // Note Input Box
                      _buildNoteInputCard(),
                      8.verticalSpace,

                      // Footnote below note input
                      Text(
                        'Goes on the service report the customer receives, and into the pool\'s history.',
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 12.sp,
                          color: const Color(0xFF7D8A99),
                          height: 1.4,
                        ),
                      ),
                      24.verticalSpace,

                      // Complete & Next Stop Button
                      _buildCompleteButton(),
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
            'Complete job',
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

  Widget _buildOverviewCard() {
    final checklist = _checklistStatus;
    final readings = _readingsStatus;
    final photoCount = _photoCount;
    final sig = _signatureBadge;

    return Container(
      width: double.infinity,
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
          // 1. Checklist
          _buildItemRow(
            icon: Icon(
              Icons.check_rounded,
              size: 20.w,
              color: AppColors.primaryBlue,
            ),
            title: 'Checklist',
            badgeText: checklist.label,
            badgeBgColor: checklist.isComplete
                ? const Color(0xFFE2F6EC)
                : AppColors.statusHighBg,
            badgeTextColor: checklist.isComplete
                ? const Color(0xFF0F7645)
                : AppColors.statusHighText,
            isTopRounded: true,
            onTap: () => _openOverviewRoute(
              Routes.techChecklist,
              extraArgs: const {'title': 'Checklist'},
            ),
          ),
          _buildDivider(),

          // 2. Readings
          _buildItemRow(
            icon: SvgPicture.asset(
              AppAssets.icFlask,
              width: 18.w,
              height: 18.w,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryBlue,
                BlendMode.srcIn,
              ),
            ),
            title: 'Readings',
            badgeText: readings.label,
            badgeBgColor: readings.isComplete
                ? const Color(0xFFE2F6EC)
                : AppColors.statusHighBg,
            badgeTextColor: readings.isComplete
                ? const Color(0xFF0F7645)
                : AppColors.statusHighText,
            onTap: () => _openOverviewRoute(Routes.techWaterReadings),
          ),
          _buildDivider(),

          // 3. Photos
          _buildItemRow(
            icon: Icon(
              Icons.camera_alt_outlined,
              size: 20.w,
              color: AppColors.primaryBlue,
            ),
            title: 'Photos',
            badgeText: '$photoCount taken',
            badgeBgColor: photoCount > 0
                ? const Color(0xFFE2F6EC)
                : const Color(0xFFF0F3F7),
            badgeTextColor: photoCount > 0
                ? const Color(0xFF0F7645)
                : const Color(0xFF5D6B7C),
            onTap: () => _openOverviewRoute(Routes.techPhotosVideo),
          ),
          _buildDivider(),

          // 4. Signature
          _buildItemRow(
            icon: SvgPicture.asset(
              AppAssets.icEdit,
              width: 18.w,
              height: 18.w,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryBlue,
                BlendMode.srcIn,
              ),
            ),
            title: 'Signature',
            badgeText: sig.label,
            badgeBgColor: sig.bg,
            badgeTextColor: sig.fg,
            isBottomRounded: true,
            onTap: () => _openOverviewRoute(Routes.techCustomerSignOff),
          ),
        ],
      ),
    );
  }

  Widget _buildItemRow({
    required Widget icon,
    required String title,
    required String badgeText,
    required Color badgeBgColor,
    required Color badgeTextColor,
    bool isTopRounded = false,
    bool isBottomRounded = false,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.vertical(
          top: isTopRounded ? Radius.circular(18.r) : Radius.zero,
          bottom: isBottomRounded ? Radius.circular(18.r) : Radius.zero,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            children: [
              // Icon container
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

              // Title
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
              ),

              // Status Badge
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: badgeBgColor,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: badgeTextColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: const Divider(height: 1, color: Color(0xFFF0F3F7)),
    );
  }

  Widget _buildSystemActionsCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'On complete, the system will',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.darkNavy,
            ),
          ),
          10.verticalSpace,
          _buildBulletItem(
              'email the service report + photos to $_customerFirstName'),
          6.verticalSpace,
          _buildBulletItem('text "on the way" to the next customer'),
        ],
      ),
    );
  }

  Widget _buildBulletItem(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '• ',
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 13.5.sp,
            color: const Color(0xFF5D6B7C),
            height: 1.4,
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.sp,
              color: const Color(0xFF5D6B7C),
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNoteInputCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _noteController,
        enabled: !_isSubmitting,
        maxLines: 4,
        style: TextStyle(
          fontFamily: AppTypography.poppinsFont,
          fontSize: 14.sp,
          color: AppColors.darkNavy,
        ),
        decoration: InputDecoration(
          hintText:
              'What did you find? Anything the customer or the office should know?',
          hintStyle: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 13.5.sp,
            color: const Color(0xFF7D8A99),
            height: 1.4,
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _buildCompleteButton() {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _onCompletePressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.primaryBlue.withValues(alpha: 0.7),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26.r),
          ),
        ),
        child: _isSubmitting
            ? SizedBox(
                width: 22.w,
                height: 22.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.white,
                ),
              )
            : Text(
                'Complete & Next Stop',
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
