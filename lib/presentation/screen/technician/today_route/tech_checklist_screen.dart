import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_visit_detail_interactor.dart';
import 'package:flutter_skeleton/domain/interactor/technician_visit_patch_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_detail_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';

/// Screen: "T8 · Checklist"
/// Reads data.checklist from in-memory Stop Detail fetched on T6 (no duplicate GET).
/// Calls PATCH /api/mob/technician/visits/{id} with If-Match ETag per tick or skip.
/// Reloads GET /api/mob/technician/visits/{id} only on 409 VERSION_CONFLICT or pull-to-refresh.
class TechChecklistScreen extends StatefulWidget {
  final String title;
  final String? visitId;
  final String? etag;
  final String? customerName;
  final TechnicianVisitDetailData? visitData;

  const TechChecklistScreen({
    super.key,
    this.title = 'Checklist',
    this.visitId,
    this.etag,
    this.customerName,
    this.visitData,
  });

  @override
  State<TechChecklistScreen> createState() => _TechChecklistScreenState();
}

class _TechChecklistScreenState extends State<TechChecklistScreen> {
  String? _visitId;
  String? _etag;
  TechnicianVisitDetailData? _visitDetail;
  bool _isLoading = false;
  String? _errorMessage;
  String? _patchingItemId;
  String? _pendingActionSignature;
  String? _pendingIdempotencyKey;

  @override
  void initState() {
    super.initState();
    _initFromMemoryOrLoad();
  }

  String? _resolveVisitId() {
    final direct = widget.visitId?.trim();
    if (direct != null && direct.isNotEmpty) return direct;
    final dataId = widget.visitData?.id?.trim();
    if (dataId != null && dataId.isNotEmpty) return dataId;
    final customer = widget.customerName?.trim();
    if (customer != null && customer.isNotEmpty) {
      try {
        return GetIt.I
            .get<StorageService>()
            .todayRoutes
            ?.data
            ?.resolveLinkIds(customerName: customer)
            .visitId;
      } catch (_) {}
    }
    return null;
  }

  void _initFromMemoryOrLoad() {
    _visitId = _resolveVisitId();
    final storage = GetIt.I.get<StorageService>();
    final id = _visitId;

    if (id != null && id.isNotEmpty) {
      if (widget.visitData != null) {
        final session = storage.saveVisitDetailSession(
          id,
          widget.visitData,
          etag: widget.etag,
        );
        _visitDetail = session.visitDetail;
        _etag = session.etag ?? widget.etag ?? storage.getVisitEtag(id);
      } else {
        final session = storage.getVisitSession(id);
        _visitDetail = session?.visitDetail;
        _etag = session?.etag ?? widget.etag ?? storage.getVisitEtag(id);
      }
    } else {
      _visitDetail = widget.visitData;
      _etag = widget.etag ?? widget.visitData?.etag;
    }

    if (_visitDetail == null && id != null && id.isNotEmpty) {
      _reloadVisitDetail(showFullLoader: true);
    }
  }

  TechnicianRoutesRepo _createRepo() =>
      TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl());

  Future<TechnicianVisitDetailResModel> _callGetVisitDetail(String id) {
    if (GetIt.I.isRegistered<GetTechnicianVisitDetail>()) {
      return GetIt.I.get<GetTechnicianVisitDetail>()(id);
    }
    return _createRepo().getVisitDetail(id);
  }

  Future<TechnicianVisitDetailResModel> _callPatchVisitChecklist({
    required String visitId,
    required List<Map<String, dynamic>> checklistItems,
    String? ifMatchEtag,
    String? idempotencyKey,
  }) {
    if (GetIt.I.isRegistered<PatchTechnicianVisit>()) {
      return GetIt.I.get<PatchTechnicianVisit>()(
        visitId: visitId,
        checklistItems: checklistItems,
        ifMatchEtag: ifMatchEtag,
        idempotencyKey: idempotencyKey,
      );
    }
    return _createRepo().patchVisitChecklist(
      visitId: visitId,
      checklistItems: checklistItems,
      ifMatchEtag: ifMatchEtag,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<void> _reloadVisitDetail({bool showFullLoader = false}) async {
    final id = _visitId;
    if (id == null || id.isEmpty) return;

    if (showFullLoader) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final res = await _callGetVisitDetail(id);
      if (!mounted) return;
      final session = GetIt.I.get<StorageService>().getVisitSession(id);
      setState(() {
        _visitDetail = res.data ?? session?.visitDetail;
        _etag = res.etag ?? res.data?.etag ?? session?.etag ?? _etag;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        if (_visitDetail == null) {
          _errorMessage =
              e is HttpException ? e.message : 'Unable to load checklist.';
        }
      });
      if (_visitDetail != null) {
        _showSnackBar(
          e is HttpException ? e.message : 'Could not refresh checklist.',
        );
      }
    }
  }

  String? _resolveMediaIdForItem(VisitChecklistItemModel item) {
    final direct = item.mediaId?.trim();
    if (direct != null && direct.isNotEmpty) return direct;
    final visitId = _visitId;
    final itemId = item.id?.trim();
    if (visitId != null && itemId != null) {
      final mapped = GetIt.I
          .get<StorageService>()
          .getVisitSession(visitId)
          ?.checklistPhotoMediaIds[itemId];
      if (mapped != null && mapped.isNotEmpty) return mapped;
    }
    return null;
  }

  Future<void> _onToggleItem(VisitChecklistItemModel item) async {
    final itemId = item.id?.trim();
    if (itemId == null || itemId.isEmpty) return;

    final nextDone = !(item.done == true);
    final mediaId = _resolveMediaIdForItem(item);
    final payload = <String, dynamic>{
      'id': itemId,
      'done': nextDone,
      if (nextDone && mediaId != null) 'mediaId': mediaId,
    };

    await _submitChecklistPatch(
      item: item,
      signature: 'toggle:$itemId:$nextDone:${mediaId ?? ''}',
      itemPayload: payload,
    );
  }

  Future<void> _onSkipItem(VisitChecklistItemModel item) async {
    final itemId = item.id?.trim();
    if (itemId == null || itemId.isEmpty) return;

    final reason = await _showSkipReasonSheet(item);
    if (!mounted || reason == null || reason.trim().isEmpty) return;

    await _submitChecklistPatch(
      item: item,
      signature: 'skip:$itemId:${reason.trim()}',
      itemPayload: <String, dynamic>{
        'id': itemId,
        'skipped': true,
        'skipReason': reason.trim(),
      },
    );
  }

  Future<void> _submitChecklistPatch({
    required VisitChecklistItemModel item,
    required String signature,
    required Map<String, dynamic> itemPayload,
  }) async {
    if (_patchingItemId != null) return;
    final visitId = _visitId;
    final itemId = item.id?.trim();
    if (visitId == null || visitId.isEmpty || itemId == null || itemId.isEmpty) {
      return;
    }

    if (_pendingActionSignature != signature || _pendingIdempotencyKey == null) {
      _pendingActionSignature = signature;
      _pendingIdempotencyKey = ApiService.generateUuidV4();
    }

    setState(() {
      _patchingItemId = itemId;
    });

    try {
      final storage = GetIt.I.get<StorageService>();
      final effectiveEtag =
          _etag ?? storage.getVisitSession(visitId)?.etag ?? storage.getVisitEtag(visitId);

      final res = await _callPatchVisitChecklist(
        visitId: visitId,
        checklistItems: [itemPayload],
        ifMatchEtag: effectiveEtag,
        idempotencyKey: _pendingIdempotencyKey,
      );
      if (!mounted) return;

      _pendingActionSignature = null;
      _pendingIdempotencyKey = null;

      final session = storage.getVisitSession(visitId);
      setState(() {
        _patchingItemId = null;
        _visitDetail = res.data ?? session?.visitDetail ?? _visitDetail;
        _etag = res.etag ?? res.data?.etag ?? session?.etag ?? _etag;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _patchingItemId = null;
      });

      if (e is ApiException &&
          (e.statusCode == 409 || e.code == 'VERSION_CONFLICT')) {
        _pendingActionSignature = null;
        _pendingIdempotencyKey = null;
        _showSnackBar(
          'Visit updated elsewhere. Refreshing checklist — please tap again.',
        );
        await _reloadVisitDetail();
        return;
      }

      if (e is ApiException && e.statusCode == 422) {
        _pendingActionSignature = null;
        _pendingIdempotencyKey = null;
        final msg = e.message.trim().isNotEmpty
            ? e.message
            : 'A confirmed photo is required before completing this item.';
        final isPhotoError = item.requiresPhoto == true ||
            msg.toLowerCase().contains('photo') ||
            msg.toLowerCase().contains('media');
        if (isPhotoError) {
          _showPhotoRequiredDialog(item, msg);
        } else {
          _showSnackBar(msg);
        }
        return;
      }

      _showSnackBar(
        e is HttpException ? e.message : 'Unable to update task. Tap to retry.',
      );
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Future<void> _showPhotoRequiredDialog(
    VisitChecklistItemModel item,
    String message,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Photo required'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _openPhotosScreen(checklistItemId: item.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Open Photos'),
          ),
        ],
      ),
    );
  }

  Future<String?> _showSkipReasonSheet(VisitChecklistItemModel item) async {
    final controller = TextEditingController(text: item.skipReason ?? '');
    const presets = <String>[
      "Customer's dog in the yard",
      'Gate locked — no access',
      'Equipment turned off / inaccessible',
      'Not needed on this visit',
    ];

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final canSubmit = controller.text.trim().isNotEmpty;
            return Padding(
              padding: EdgeInsets.only(
                left: 20.w,
                right: 20.w,
                top: 18.h,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20.h,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Skip task',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkNavy,
                    ),
                  ),
                  6.verticalSpace,
                  Text(
                    item.label ?? 'Checklist item',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 13.sp,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  12.verticalSpace,
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: presets
                        .map(
                          (preset) => ActionChip(
                            label: Text(
                              preset,
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 11.5.sp,
                                color: AppColors.darkNavy,
                              ),
                            ),
                            backgroundColor: const Color(0xFFF1F5F9),
                            side: BorderSide.none,
                            onPressed: () {
                              setModalState(() {
                                controller.text = preset;
                                controller.selection = TextSelection.fromPosition(
                                  TextPosition(offset: preset.length),
                                );
                              });
                            },
                          ),
                        )
                        .toList(),
                  ),
                  12.verticalSpace,
                  TextField(
                    controller: controller,
                    maxLines: 2,
                    autofocus: true,
                    onChanged: (_) => setModalState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Reason for skipping (shown on visit report)',
                      hintStyle: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 13.sp,
                        color: const Color(0xFF94A3B8),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                    ),
                  ),
                  16.verticalSpace,
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24.r),
                            ),
                            side: const BorderSide(color: Color(0xFFE2E8F0)),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                          child: const Text('Cancel'),
                        ),
                      ),
                      12.horizontalSpace,
                      Expanded(
                        child: ElevatedButton(
                          onPressed: canSubmit
                              ? () => Navigator.of(sheetContext)
                                  .pop(controller.text.trim())
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF59E0B),
                            disabledBackgroundColor: const Color(0xFFE2E8F0),
                            foregroundColor: AppColors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24.r),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                          child: const Text('Confirm Skip'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    controller.dispose();
    return result;
  }

  void _openPhotosScreen({String? checklistItemId}) {
    Navigator.of(context).pushNamed(
      Routes.techPhotosVideo,
      arguments: <String, dynamic>{
        'visitId': _visitId,
        'visitData': _visitDetail,
        if (checklistItemId != null) 'checklistItemId': checklistItemId,
      },
    ).then((_) {
      if (!mounted) return;
      final id = _visitId;
      if (id == null || id.isEmpty) return;
      final session = GetIt.I.get<StorageService>().getVisitSession(id);
      if (session != null) {
        setState(() {
          _visitDetail = session.visitDetail ?? _visitDetail;
          _etag = session.etag ?? _etag;
        });
      }
    });
  }

  void _onNextPressed() {
    Navigator.of(context).pushNamed(
      Routes.techWaterReadings,
      arguments: <String, dynamic>{
        'visitId': _visitId,
        'etag': _etag,
        'customerName': widget.customerName ?? _visitDetail?.customer?.name,
        'visitData': _visitDetail,
      },
    );
  }

  List<_ChecklistSectionGroup> _groupChecklistItems(
    List<VisitChecklistItemModel> items,
  ) {
    final grouped = <String, List<VisitChecklistItemModel>>{};
    for (final item in items) {
      final rawSection = item.section?.trim();
      final key = (rawSection == null || rawSection.isEmpty) ? '' : rawSection;
      grouped.putIfAbsent(key, () => <VisitChecklistItemModel>[]).add(item);
    }
    return grouped.entries
        .map(
          (entry) => _ChecklistSectionGroup(
            sectionTitle: entry.key.isEmpty ? null : entry.key,
            items: entry.value,
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final checklist = _visitDetail?.checklist;
    final items = checklist?.items ?? const <VisitChecklistItemModel>[];
    final requiredDone = checklist?.requiredDone ??
        items
            .where((item) => item.requiredField == true && item.done == true)
            .length;
    final requiredTotal = checklist?.requiredTotal ??
        items.where((item) => item.requiredField == true).length;
    final canProceed = _visitDetail != null &&
        (requiredTotal == 0 || requiredDone >= requiredTotal);

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeaderBar(requiredDone, requiredTotal),
            Expanded(
              child: _isLoading
                  ? const FullScreenLoader()
                  : _errorMessage != null && _visitDetail == null
                      ? _buildErrorState()
                      : _buildBody(
                          items: items,
                          canProceed: canProceed,
                          requiredDone: requiredDone,
                          requiredTotal: requiredTotal,
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderBar(int requiredDone, int requiredTotal) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Row(
        children: [
          InkWell(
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
          Expanded(
            child: Center(
              child: Text(
                widget.title,
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 17.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkNavy,
                ),
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: requiredTotal > 0 && requiredDone >= requiredTotal
                  ? const Color(0xFFE2F6EC)
                  : const Color(0xFFEBF1F8),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Text(
              '$requiredDone / $requiredTotal required',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w700,
                color: requiredTotal > 0 && requiredDone >= requiredTotal
                    ? const Color(0xFF0F7645)
                    : AppColors.darkNavy,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _errorMessage ?? 'Unable to load checklist.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 14.sp,
                color: const Color(0xFF64748B),
              ),
            ),
            16.verticalSpace,
            ElevatedButton(
              onPressed: () => _reloadVisitDetail(showFullLoader: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24.r),
                ),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody({
    required List<VisitChecklistItemModel> items,
    required bool canProceed,
    required int requiredDone,
    required int requiredTotal,
  }) {
    final groups = _groupChecklistItems(items);
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => _reloadVisitDetail(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
              children: [
                Text(
                  'Swipe or tap · *required · photo required',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF7D8A99),
                  ),
                ),
                14.verticalSpace,
                if (groups.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                    child: Text(
                      'No checklist tasks for this visit.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 14.sp,
                        color: const Color(0xFF7D8A99),
                      ),
                    ),
                  )
                else
                  ...groups.map(
                    (group) => Padding(
                      padding: EdgeInsets.only(bottom: 16.h),
                      child: _buildChecklistSectionCard(group),
                    ),
                  ),
                12.verticalSpace,
              ],
            ),
          ),
        ),
        _buildBottomFooter(
          canProceed: canProceed,
          requiredDone: requiredDone,
          requiredTotal: requiredTotal,
        ),
      ],
    );
  }

  Widget _buildChecklistSectionCard(_ChecklistSectionGroup group) {
    final doneCount =
        group.items.where((item) => item.done == true).length;
    final totalCount = group.items.length;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (group.sectionTitle != null) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      group.sectionTitle!,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 15.5.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkNavy,
                      ),
                    ),
                  ),
                  8.horizontalSpace,
                  Text(
                    '$doneCount/$totalCount',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF7D8A99),
                    ),
                  ),
                ],
              ),
            ),
            Divider(
              height: 1.h,
              thickness: 1.h,
              color: const Color(0xFFEFF3F8),
            ),
          ],
          for (int i = 0; i < group.items.length; i++) ...[
            _buildTaskRow(
              group.items[i],
              isTop: group.sectionTitle == null && i == 0,
              isBottom: i == group.items.length - 1,
            ),
            if (i < group.items.length - 1)
              Divider(
                height: 1.h,
                thickness: 1.h,
                color: const Color(0xFFEFF3F8),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildTaskRow(
    VisitChecklistItemModel item, {
    bool isTop = false,
    bool isBottom = false,
  }) {
    final itemId = item.id?.trim() ?? item.label ?? '';
    final isDone = item.done == true;
    final isSkipped = item.skipped == true;
    final isRequired = item.requiredField == true;
    final requiresPhoto = item.requiresPhoto == true;
    final hasPhoto = _resolveMediaIdForItem(item) != null;
    final isPatching = _patchingItemId != null && _patchingItemId == itemId;

    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: isTop ? Radius.circular(18.r) : Radius.zero,
        bottom: isBottom ? Radius.circular(18.r) : Radius.zero,
      ),
      child: Dismissible(
        key: ValueKey<String>('checklist_item_${item.id ?? item.label}'),
        direction: DismissDirection.endToStart,
        confirmDismiss: (_) async {
          if (_patchingItemId != null) return false;
          await _onSkipItem(item);
          return false;
        },
        background: Container(
          color: const Color(0xFFFEF3C7),
          alignment: Alignment.centerRight,
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.skip_next_rounded,
                size: 20.w,
                color: const Color(0xFFB45309),
              ),
              6.horizontalSpace,
              Text(
                'Skip',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFB45309),
                ),
              ),
            ],
          ),
        ),
        child: Material(
          color: AppColors.white,
          child: InkWell(
            onTap: _patchingItemId == null ? () => _onToggleItem(item) : null,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildStatusIndicator(
                    isDone: isDone,
                    isSkipped: isSkipped,
                    isPatching: isPatching,
                  ),
                  12.horizontalSpace,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: TextStyle(
                                    fontFamily: AppTypography.poppinsFont,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                    color: isDone
                                        ? const Color(0xFF9AA5B5)
                                        : AppColors.darkNavy,
                                    decoration: isDone
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                    decorationColor: const Color(0xFF9AA5B5),
                                  ),
                                  children: [
                                    TextSpan(text: item.label ?? ''),
                                    if (isRequired)
                                      const TextSpan(
                                        text: ' *',
                                        style: TextStyle(
                                          color: Color(0xFFE53935),
                                          fontWeight: FontWeight.w700,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (isSkipped) ...[
                          4.verticalSpace,
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 3.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Text(
                              (item.skipReason != null &&
                                      item.skipReason!.trim().isNotEmpty)
                                  ? 'Skipped: ${item.skipReason!.trim()}'
                                  : 'Skipped',
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 11.5.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF92400E),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (requiresPhoto) ...[
                    8.horizontalSpace,
                    InkWell(
                      onTap: () => _openPhotosScreen(checklistItemId: item.id),
                      borderRadius: BorderRadius.circular(12.r),
                      child: Padding(
                        padding: EdgeInsets.all(4.w),
                        child: Icon(
                          hasPhoto
                              ? Icons.photo_camera_rounded
                              : Icons.photo_camera_outlined,
                          size: 19.w,
                          color: hasPhoto
                              ? AppColors.primaryBlue
                              : const Color(0xFF7D8A99),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIndicator({
    required bool isDone,
    required bool isSkipped,
    required bool isPatching,
  }) {
    if (isPatching) {
      return SizedBox(
        width: 22.w,
        height: 22.w,
        child: const CircularProgressIndicator(strokeWidth: 2),
      );
    }
    if (isSkipped) {
      return Container(
        width: 22.w,
        height: 22.w,
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(6.r),
          border: Border.all(color: const Color(0xFFF59E0B), width: 1.5),
        ),
        child: Center(
          child: Icon(
            Icons.skip_next_rounded,
            size: 15.w,
            color: const Color(0xFFB45309),
          ),
        ),
      );
    }
    return Container(
      width: 22.w,
      height: 22.w,
      decoration: BoxDecoration(
        color: isDone ? AppColors.primaryBlue : Colors.transparent,
        borderRadius: BorderRadius.circular(6.r),
        border: Border.all(
          color: isDone ? AppColors.primaryBlue : const Color(0xFFB0BCCB),
          width: 1.5,
        ),
      ),
      child: isDone
          ? Center(
              child: Icon(
                Icons.check_rounded,
                size: 15.w,
                color: AppColors.white,
              ),
            )
          : null,
    );
  }

  Widget _buildBottomFooter({
    required bool canProceed,
    required int requiredDone,
    required int requiredTotal,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 18.h),
      decoration: const BoxDecoration(
        color: Color(0xFFF7FAFC),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!canProceed) ...[
            Text(
              'Complete the required tasks — some need a photo to continue',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                color: const Color(0xFF7D8A99),
              ),
            ),
            10.verticalSpace,
          ],
          SizedBox(
            width: double.infinity,
            height: 52.h,
            child: ElevatedButton(
              onPressed: canProceed ? _onNextPressed : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                disabledBackgroundColor: const Color(0xFFCDE0F9),
                foregroundColor: AppColors.white,
                disabledForegroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26.r),
                ),
              ),
              child: Text(
                'Next → Readings',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 15.5.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistSectionGroup {
  final String? sectionTitle;
  final List<VisitChecklistItemModel> items;

  const _ChecklistSectionGroup({
    required this.sectionTitle,
    required this.items,
  });
}
