import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_constants.dart' as api_constants;
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_shopping_list_model.dart';
import 'package:flutter_skeleton/domain/model/technician_work_orders_model.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/shopping_list/shopping_list_screen.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

/// Screen: "T17 · Work order detail"
class TechWorkOrderDetailScreen extends StatefulWidget {
  final String? workOrderId;
  final String orderNumber;
  final String? customer;
  final String type;
  final String? priority;
  final Color? priorityBgColor;
  final Color? priorityTextColor;
  final String status;
  final Color? statusBgColor;
  final Color? statusTextColor;
  final String dueDate;
  final String scopeOfWork;
  final String customerNote;
  final int partsCount;

  const TechWorkOrderDetailScreen({
    super.key,
    this.workOrderId,
    this.orderNumber = 'WO #1042',
    this.customer,
    this.type = 'Repair',
    this.priority,
    this.priorityBgColor,
    this.priorityTextColor,
    this.status = 'Approved',
    this.statusBgColor,
    this.statusTextColor,
    this.dueDate = 'Fri 8 Aug',
    this.scopeOfWork = '',
    this.customerNote = '',
    this.partsCount = 0,
  });

  @override
  State<TechWorkOrderDetailScreen> createState() =>
      _TechWorkOrderDetailScreenState();
}

class _TechWorkOrderDetailScreenState extends State<TechWorkOrderDetailScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  final TextEditingController _noteController = TextEditingController();

  TechnicianWorkOrderDetailData? _detail;
  List<ShoppingListItemDto> _selectedShoppingItems = const [];
  List<TechnicianWorkOrderPartItem> _fallbackPartsUsed = const [];
  final Set<String> _toggledShoppingItemIds = <String>{};
  bool _isLoading = false;
  String? _errorMessage;

  bool _isUploadingPhoto = false;
  File? _pendingLocalPhoto;
  String? _pendingPhotoClientUuid;
  String? _pendingUploadUrlIdemKey;
  String? _pendingAttachPhotoIdemKey;
  String? _pendingStorageKey;
  bool _pendingPutDone = false;

  final Set<String> _togglingItemIds = <String>{};
  final Map<String, String> _checklistIdemKeys = <String, String>{};

  bool _isCompleting = false;
  String? _pendingCompleteIdemKey;

  String get _effectiveWorkOrderId =>
      (widget.workOrderId?.trim().isNotEmpty ?? false)
          ? widget.workOrderId!.trim()
          : (_detail?.id?.trim() ?? '');

  bool get _hasWorkOrderId => _effectiveWorkOrderId.isNotEmpty;

  @override
  void initState() {
    super.initState();
    final id = widget.workOrderId?.trim() ?? '';
    if (id.isNotEmpty) {
      _restorePersistedParts(id);
      _fetchWorkOrderDetail(showFullLoader: true);
    }
  }

  void _restorePersistedParts(String workOrderId) {
    if (workOrderId.isEmpty) return;
    final raw =
        GetIt.I.get<StorageService>().getWorkOrderSelectedParts(workOrderId);
    if (raw.isEmpty) return;
    final restored = raw
        .map(ShoppingListItemDto.fromJson)
        .map(
          (item) => item.copyWith(
            installed: true,
            status: 'used',
          ),
        )
        .toList();
    _selectedShoppingItems = restored;
    _toggledShoppingItemIds
      ..clear()
      ..addAll(
        restored
            .map((e) => e.id?.trim() ?? '')
            .where((id) => id.isNotEmpty),
      );
    _fallbackPartsUsed = _partsFromDtos(restored);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  ({String? stopId, String? visitId}) _resolveStopLink() {
    try {
      if (!GetIt.I.isRegistered<StorageService>()) {
        return (stopId: null, visitId: null);
      }
      final routesData = GetIt.I.get<StorageService>().todayRoutes?.data;
      if (routesData == null) return (stopId: null, visitId: null);

      final woId = _effectiveWorkOrderId;
      if (woId.isNotEmpty) {
        for (final route in routesData.routes ?? const []) {
          for (final stop in route.stops ?? const []) {
            if (stop.workOrder?.id?.trim() == woId) {
              final sId = stop.id?.trim();
              final vId = stop.visitId?.trim();
              if ((sId != null && sId.isNotEmpty) ||
                  (vId != null && vId.isNotEmpty)) {
                return (
                  stopId: (sId != null && sId.isNotEmpty) ? sId : null,
                  visitId: (vId != null && vId.isNotEmpty) ? vId : null,
                );
              }
            }
          }
        }
      }

      final cust = _displayCustomer?.trim();
      if (cust != null && cust.isNotEmpty) {
        final linked = routesData.resolveLinkIds(customerName: cust);
        return (stopId: linked.stopId, visitId: linked.visitId);
      }
    } catch (_) {}
    return (stopId: null, visitId: null);
  }

  List<ShoppingListItemDto> _matchingInstalledShoppingItems(
    List<ShoppingListItemDto> items, {
    required bool hasStopScope,
    Set<String> toggledIds = const {},
  }) {
    final woId = _effectiveWorkOrderId;
    final custLower = _displayCustomer?.trim().toLowerCase() ?? '';

    return items.where((item) {
      if (!item.installed) return false;
      if (hasStopScope) return true;
      final itemId = item.id?.trim() ?? '';
      if (itemId.isNotEmpty && toggledIds.contains(itemId)) return true;
      final itemWoId = item.workOrderId?.trim() ?? '';
      if (woId.isNotEmpty && itemWoId == woId) return true;
      final itemCust = item.customerName?.trim().toLowerCase() ?? '';
      if (custLower.isNotEmpty && itemCust == custLower) return true;
      return false;
    }).toList();
  }

  List<TechnicianWorkOrderPartItem> _partsFromDtos(
    List<ShoppingListItemDto> items,
  ) {
    return items
        .map(
          (item) => TechnicianWorkOrderPartItem(
            name: item.name.isNotEmpty ? item.name : 'Part',
            quantity: item.quantity,
          ),
        )
        .toList();
  }

  Future<void> _fetchWorkOrderDetail({
    bool showFullLoader = false,
    bool preserveFallbackIfServerEmpty = false,
  }) async {
    final id = _effectiveWorkOrderId;
    if (id.isEmpty) return;

    if (showFullLoader && mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final interactor = GetIt.I.get<Interactor>();
      final res = await interactor.getTechnicianWorkOrderDetail(id);
      if (!mounted) return;

      final detail = res.data ?? _detail;
      final isDetailDone = _isDetailCompleted(detail);
      List<ShoppingListItemDto> selectedItems =
          (!isDetailDone &&
                  (preserveFallbackIfServerEmpty ||
                      _selectedShoppingItems.isNotEmpty))
              ? _selectedShoppingItems
              : const [];
      List<TechnicianWorkOrderPartItem> fallbackParts =
          (!isDetailDone &&
                  (preserveFallbackIfServerEmpty ||
                      _fallbackPartsUsed.isNotEmpty))
              ? _fallbackPartsUsed
              : const [];

      if (detail != null &&
          !isDetailDone &&
          detail.partsUsed.isEmpty &&
          !preserveFallbackIfServerEmpty) {
        final link = _resolveStopLink();
        final hasStopScope = link.stopId != null && link.stopId!.isNotEmpty;
        try {
          final shopRes = await interactor.getTechnicianShoppingList(
            stopId: hasStopScope ? link.stopId : null,
          );
          if (shopRes.data != null) {
            final matched = _matchingInstalledShoppingItems(
              shopRes.data!.items,
              hasStopScope: hasStopScope,
              toggledIds: _toggledShoppingItemIds,
            );
            if (matched.isNotEmpty || hasStopScope) {
              selectedItems = matched;
              fallbackParts = _partsFromDtos(matched);
              GetIt.I.get<StorageService>().saveWorkOrderSelectedParts(
                    id,
                    selectedItems.map((e) => e.toJson()).toList(),
                  );
            }
          }
        } catch (_) {}
      }

      if (!mounted) return;
      if (detail != null && (detail.partsUsed.isNotEmpty || isDetailDone)) {
        GetIt.I.get<StorageService>().saveWorkOrderSelectedParts(id, const []);
      }
      setState(() {
        _detail = detail;
        if (detail != null && (detail.partsUsed.isNotEmpty || isDetailDone)) {
          _selectedShoppingItems = const [];
          _fallbackPartsUsed = const [];
        } else {
          _selectedShoppingItems = selectedItems;
          _fallbackPartsUsed = fallbackParts;
        }
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      final msg = e is HttpException
          ? e.message
          : 'Unable to load work order detail.';
      setState(() {
        _isLoading = false;
        if (_detail == null) {
          _errorMessage = msg;
        }
      });
      if (_detail != null) {
        _showToast(msg, isError: true);
      }
    }
  }

  Future<void> _showPhotoSourcePicker() async {
    if (_isUploadingPhoto) return;
    if (_detail != null && !_detail!.canAddPhoto) {
      _showToast('Photos cannot be added to this work order.', isError: true);
      return;
    }

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add Work Order Photo',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
                12.verticalSpace,
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.primaryBlue,
                  ),
                  title: Text(
                    'Take photo',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.primaryBlue,
                  ),
                  title: Text(
                    'Choose from gallery',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null || !mounted) return;

    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );
      if (photo == null || !mounted) return;

      final file = File(photo.path);
      setState(() {
        _pendingLocalPhoto = file;
        _pendingPhotoClientUuid = ApiService.generateUuidV4();
        _pendingUploadUrlIdemKey = ApiService.generateUuidV4();
        _pendingAttachPhotoIdemKey = ApiService.generateUuidV4();
        _pendingStorageKey = null;
        _pendingPutDone = false;
      });
      await _uploadPendingPhoto();
    } catch (e) {
      if (!mounted) return;
      _showToast('Could not select photo.', isError: true);
    }
  }

  String _inferMimeType(String path) {
    final lower = path.trim().toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.heic')) return 'image/heic';
    return 'image/jpeg';
  }

  Future<void> _uploadPendingPhoto() async {
    final file = _pendingLocalPhoto;
    final workOrderId = _effectiveWorkOrderId;
    if (file == null || workOrderId.isEmpty || _isUploadingPhoto) return;

    setState(() => _isUploadingPhoto = true);

    try {
      final interactor = GetIt.I.get<Interactor>();
      final bytes = await file.readAsBytes();
      final mimeType = _inferMimeType(file.path);

      // Step 1: Get upload URL (purpose: work_order_photo)
      String storageKey = _pendingStorageKey ?? '';
      if (storageKey.isEmpty || !_pendingPutDone) {
        _pendingPhotoClientUuid ??= ApiService.generateUuidV4();
        _pendingUploadUrlIdemKey ??= ApiService.generateUuidV4();
        final uploadRes = await interactor.getTechnicianUploadUrl(
          purpose: 'work_order_photo',
          mimeType: mimeType,
          clientUuid: _pendingPhotoClientUuid!,
          idempotencyKey: _pendingUploadUrlIdemKey,
        );
        final uploadData = uploadRes.data;
        final uploadUrl = uploadData?.uploadUrl?.trim() ?? '';
        storageKey = uploadData?.storageKey?.trim() ?? '';
        final maxBytes = uploadData?.maxBytes;
        if (uploadUrl.isEmpty || storageKey.isEmpty) {
          throw const ApiException('Unable to prepare photo upload.');
        }
        if (maxBytes != null && bytes.length > maxBytes) {
          throw const ApiException('Photo exceeds maximum allowed size.');
        }
        _pendingStorageKey = storageKey;

        // Step 2: PUT file bytes to signed uploadUrl (no Authorization header)
        final headers = Map<String, String>.from(uploadData?.headers ?? {});
        headers.putIfAbsent('Content-Type', () => mimeType);
        await interactor.uploadFileToSignedUrl(
          uploadUrl: uploadUrl,
          bytes: bytes,
          headers: headers,
        );
        _pendingPutDone = true;
      }

      // Step 3: Attach uploaded storageKey to work order
      _pendingAttachPhotoIdemKey ??= ApiService.generateUuidV4();
      final attachRes = await interactor.addTechnicianWorkOrderPhoto(
        workOrderId: workOrderId,
        storageKey: storageKey,
        idempotencyKey: _pendingAttachPhotoIdemKey,
      );

      if (!mounted) return;
      setState(() {
        if (_detail != null && attachRes.photos.isNotEmpty) {
          _detail = _detail!.copyWith(photos: attachRes.photos);
        }
        _pendingLocalPhoto = null;
        _pendingPhotoClientUuid = null;
        _pendingUploadUrlIdemKey = null;
        _pendingAttachPhotoIdemKey = null;
        _pendingStorageKey = null;
        _pendingPutDone = false;
        _isUploadingPhoto = false;
      });
      _showToast('Photo added.');
      _fetchWorkOrderDetail(
        showFullLoader: false,
        preserveFallbackIfServerEmpty: true,
      );
    } catch (e) {
      if (!mounted) return;
      // Keep clientUuid / idempotency keys / storageKey so tapping retry resumes cleanly.
      setState(() => _isUploadingPhoto = false);
      final msg =
          e is HttpException ? e.message : 'Photo upload failed. Tap to retry.';
      _showToast(msg, isError: true);
    }
  }

  Future<void> _toggleChecklistItem(TechnicianWorkOrderChecklistItem item) async {
    final workOrderId = _effectiveWorkOrderId;
    if (workOrderId.isEmpty || item.id.isEmpty) return;
    if (_togglingItemIds.contains(item.id) || _isCompleted) return;

    final nextDone = !item.done;
    final idemKey =
        _checklistIdemKeys.putIfAbsent(item.id, ApiService.generateUuidV4);

    // Optimistic update
    final previousDetail = _detail;
    if (previousDetail != null) {
      final updatedList = previousDetail.checklist
          .map((c) => c.id == item.id ? c.copyWith(done: nextDone) : c)
          .toList();
      setState(() {
        _togglingItemIds.add(item.id);
        _detail = previousDetail.copyWith(checklist: updatedList);
      });
    } else {
      setState(() => _togglingItemIds.add(item.id));
    }

    try {
      final res = await GetIt.I.get<Interactor>().toggleTechnicianWorkOrderChecklist(
            workOrderId: workOrderId,
            itemId: item.id,
            done: nextDone,
            idempotencyKey: idemKey,
          );
      if (!mounted) return;
      _checklistIdemKeys.remove(item.id);
      setState(() {
        _togglingItemIds.remove(item.id);
        if (res.data != null) {
          _detail = res.data;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _togglingItemIds.remove(item.id);
        _detail = previousDetail;
      });
      final msg = e is HttpException
          ? e.message
          : 'Could not update checklist item.';
      _showToast(msg, isError: true);
    }
  }

  Future<void> _markComplete() async {
    final workOrderId = _effectiveWorkOrderId;
    if (workOrderId.isEmpty || _isCompleting) return;

    final missingReason = _completionBlockerMessage;
    if (missingReason != null) {
      _showToast(missingReason, isError: true);
      return;
    }

    _pendingCompleteIdemKey ??= ApiService.generateUuidV4();
    setState(() => _isCompleting = true);

    try {
      final res = await GetIt.I.get<Interactor>().completeTechnicianWorkOrder(
            workOrderId: workOrderId,
            note: _noteController.text.trim(),
            idempotencyKey: _pendingCompleteIdemKey,
          );
      if (!mounted) return;

      _pendingCompleteIdemKey = null;
      GetIt.I
          .get<StorageService>()
          .saveWorkOrderSelectedParts(workOrderId, const []);
      final completedData = res.data;
      setState(() {
        if (completedData != null) {
          _detail = completedData;
        }
        _isCompleting = false;
      });

      final String toastMsg;
      if (completedData?.invoiceId?.isNotEmpty == true) {
        toastMsg = 'Work order completed and invoice created.';
      } else {
        toastMsg = 'Work order marked complete.';
      }
      _showToast(toastMsg);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      // Retain _pendingCompleteIdemKey so retry reuses the same Idempotency-Key.
      setState(() => _isCompleting = false);
      final msg = e is HttpException
          ? e.message
          : 'Could not complete work order. Please try again.';
      _showToast(msg, isError: true);
    }
  }

  bool _isDetailCompleted(TechnicianWorkOrderDetailData? detail) {
    final statusKey = detail?.status?.key?.trim().toLowerCase() ?? '';
    return statusKey == 'completed' ||
        statusKey == 'done' ||
        (detail?.completedAt?.trim().isNotEmpty ?? false);
  }

  bool get _isCompleted => _isDetailCompleted(_detail);

  String? get _completionBlockerMessage {
    if (_isCompleted) return 'This work order is already completed.';
    final d = _detail;
    if (d == null) return null;
    final unticked = d.checklist.where((c) => !c.done).length;
    if (unticked > 0) {
      return 'Complete all checklist items ($unticked remaining).';
    }
    if (d.photos.length < d.photosRequired) {
      final remaining = d.photosRequired - d.photos.length;
      return 'Add $remaining more required ${remaining == 1 ? 'photo' : 'photos'}.';
    }
    if (!d.canComplete) {
      return 'This work order cannot be completed right now.';
    }
    return null;
  }

  void _showToast(String message, {bool isError = false}) {
    if (!mounted || message.trim().isEmpty) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? const Color(0xFFC5221F) : null,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  String _resolvePhotoUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (trimmed.startsWith('/')) {
      return '${api_constants.baseUrl}$trimmed';
    }
    return '${api_constants.baseUrl}/$trimmed';
  }

  void _openPhotoPreview(String url) {
    final resolved = _resolvePhotoUrl(url);
    String token = '';
    if (GetIt.I.isRegistered<StorageService>()) {
      token = GetIt.I.get<StorageService>().authToken;
    }
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.all(16.w),
        child: Stack(
          children: [
            InteractiveViewer(
              child: Image.network(
                resolved,
                fit: BoxFit.contain,
                headers: token.isNotEmpty && !resolved.contains('/storage/local/')
                    ? {'Authorization': 'Bearer $token'}
                    : null,
              ),
            ),
            Positioned(
              top: 8.h,
              right: 8.w,
              child: IconButton(
                onPressed: () => Navigator.of(ctx).pop(),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDueDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'No due date';
    try {
      final dt = DateTime.parse(raw.trim()).toLocal();
      return DateFormat('EEE d MMM').format(dt);
    } catch (_) {
      return raw.trim();
    }
  }

  String _formatCompletedAt(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    try {
      final dt = DateTime.parse(raw.trim()).toLocal();
      return DateFormat('EEE d MMM, h:mm a').format(dt);
    } catch (_) {
      return raw.trim();
    }
  }

  String _formatCents(int cents) {
    return '\$${(cents / 100).toStringAsFixed(2)}';
  }

  ({String label, Color bg, Color fg}) _resolveStatusBadge() {
    final d = _detail;
    if (d != null) {
      final key = (d.status?.key ?? '').trim().toLowerCase();
      final label = (d.status?.label?.trim().isNotEmpty ?? false)
          ? d.status!.label!.trim()
          : (key.isNotEmpty
              ? '${key[0].toUpperCase()}${key.substring(1)}'
              : widget.status);
      if (key == 'urgent') {
        return (
          label: label,
          bg: const Color(0xFFFFECEB),
          fg: const Color(0xFFD63B30),
        );
      }
      if (key == 'completed' || key == 'done') {
        return (
          label: label,
          bg: const Color(0xFFEAF8F0),
          fg: const Color(0xFF0F7645),
        );
      }
      if (key == 'approved') {
        return (
          label: label,
          bg: const Color(0xFFEAF8F0),
          fg: const Color(0xFF0F7645),
        );
      }
      return (
        label: label,
        bg: const Color(0xFFE8F1FE),
        fg: AppColors.primaryBlue,
      );
    }

    if (widget.priority != null) {
      return (
        label: widget.priority!,
        bg: widget.priorityBgColor ?? const Color(0xFFFFECEB),
        fg: widget.priorityTextColor ?? const Color(0xFFD63B30),
      );
    }
    return (
      label: widget.status,
      bg: widget.statusBgColor ?? const Color(0xFFEAF8F0),
      fg: widget.statusTextColor ?? const Color(0xFF0F7645),
    );
  }

  String get _displayOrderNumber {
    final numStr = _detail?.number.trim() ?? '';
    if (numStr.isNotEmpty) return numStr;
    return widget.orderNumber;
  }

  String? get _displayCustomer {
    final name = _detail?.customer?.name?.trim() ?? '';
    if (name.isNotEmpty) return name;
    return widget.customer;
  }

  String? get _displayPool => _detail?.pool?.name?.trim();

  String get _displayType {
    final t = _detail?.type?.trim() ?? '';
    if (t.isNotEmpty) return t;
    return widget.type;
  }

  String get _displayDue {
    if (_detail != null) {
      return _formatDueDate(_detail!.dueDate);
    }
    return widget.dueDate;
  }

  String get _displayScope {
    final s = _detail?.scopeOfWork?.trim() ?? '';
    if (s.isNotEmpty) return s;
    final t = _detail?.title.trim() ?? '';
    if (t.isNotEmpty) return t;
    return widget.scopeOfWork;
  }

  String get _displayCustomerNote {
    if (_detail != null) {
      return _detail!.customerNote?.trim() ?? '';
    }
    return widget.customerNote.trim();
  }

  List<TechnicianWorkOrderPartItem> get _effectivePartsUsed {
    final serverParts = _detail?.partsUsed ?? const [];
    if (serverParts.isNotEmpty) return serverParts;
    return _fallbackPartsUsed;
  }

  int get _displayPartsCount {
    if (_detail != null || _fallbackPartsUsed.isNotEmpty) {
      return _effectivePartsUsed.length;
    }
    return widget.partsCount;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeaderBar(context),
            Expanded(
              child: _isLoading && _detail == null
                  ? const FullScreenLoader()
                  : _errorMessage != null && _detail == null
                      ? _buildErrorState()
                      : RefreshIndicator(
                          onRefresh: () =>
                              _fetchWorkOrderDetail(showFullLoader: false),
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
                                _buildMetaCard(),
                                16.verticalSpace,

                                if (_displayScope.isNotEmpty) ...[
                                  _buildScopeOfWorkCard(),
                                  16.verticalSpace,
                                ],

                                if (_displayCustomerNote.isNotEmpty) ...[
                                  _buildCustomerNoteCard(),
                                  16.verticalSpace,
                                ],

                                if ((_detail?.checklist.isNotEmpty ??
                                    false)) ...[
                                  _buildChecklistCard(),
                                  16.verticalSpace,
                                ],

                                _buildPartsUsedCard(context),
                                20.verticalSpace,

                                if (!_isCompleted ||
                                    (_detail?.photos.isNotEmpty ?? false) ||
                                    _pendingLocalPhoto != null) ...[
                                  _buildPhotosSection(),
                                  20.verticalSpace,
                                ],

                                if (_isCompleted &&
                                    (_detail?.completionNote
                                            ?.trim()
                                            .isNotEmpty ??
                                        false)) ...[
                                  _buildReadOnlyCompletionNoteCard(
                                    _detail!.completionNote!.trim(),
                                  ),
                                  20.verticalSpace,
                                ],

                                if (!_isCompleted && _hasWorkOrderId) ...[
                                  _buildCompletionNoteCard(),
                                  20.verticalSpace,
                                ],

                                if (_isCompleted)
                                  _buildCompletedFooter()
                                else
                                  _buildMarkCompleteButton(context),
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

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _errorMessage ?? 'Unable to load work order.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 14.sp,
                color: AppColors.textGrey,
              ),
            ),
            16.verticalSpace,
            ElevatedButton(
              onPressed: () => _fetchWorkOrderDetail(showFullLoader: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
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
          Text(
            _displayOrderNumber,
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

  Widget _buildMetaCard() {
    final badge = _resolveStatusBadge();
    final customerName = _displayCustomer;
    final poolName = _displayPool;
    final hasPriority = _detail == null && widget.priority != null;
    final completedAtText = _formatCompletedAt(_detail?.completedAt);
    final completedBy = _detail?.completedBy?.trim() ?? '';
    final totalCents = _detail?.totalInCents;
    final roughCents = _detail?.roughPriceInCents;
    final hasInvoice = _detail?.invoiceId?.trim().isNotEmpty ?? false;
    final hasDueDate = _detail == null ||
        (_detail?.dueDate?.trim().isNotEmpty ?? false);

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
          if (_detail?.title.trim().isNotEmpty ?? false) ...[
            _buildRow('Title', _detail!.title.trim(), isBoldValue: true),
            14.verticalSpace,
          ],
          if (customerName != null && customerName.isNotEmpty) ...[
            _buildRow('Customer', customerName, isBoldValue: true),
            14.verticalSpace,
          ],
          if (poolName != null && poolName.isNotEmpty) ...[
            _buildRow('Pool', poolName, isBoldValue: true),
            14.verticalSpace,
          ],
          _buildRow('Type', _displayType, isBoldValue: true),
          14.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                hasPriority ? 'Priority' : 'Status',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 14.sp,
                  color: const Color(0xFF7D8A99),
                  fontWeight: FontWeight.w400,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: badge.bg,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  badge.label,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: badge.fg,
                  ),
                ),
              ),
            ],
          ),
          if (_isCompleted && completedAtText.isNotEmpty) ...[
            14.verticalSpace,
            _buildRow('Completed', completedAtText, isBoldValue: true),
          ],
          if (_isCompleted && completedBy.isNotEmpty) ...[
            14.verticalSpace,
            _buildRow('Completed by', completedBy, isBoldValue: true),
          ],
          if (!_isCompleted || hasDueDate) ...[
            14.verticalSpace,
            _buildRow('Due', _displayDue, isBoldValue: true),
          ],
          if (_isCompleted && totalCents != null && totalCents > 0) ...[
            14.verticalSpace,
            _buildRow('Total', _formatCents(totalCents), isBoldValue: true),
          ] else if (_isCompleted && roughCents != null && roughCents > 0) ...[
            14.verticalSpace,
            _buildRow('Estimate', _formatCents(roughCents), isBoldValue: true),
          ],
          if (_isCompleted && hasInvoice) ...[
            14.verticalSpace,
            _buildRow('Invoice', 'Created', isBoldValue: true),
          ],
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isBoldValue = false}) {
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
              color: AppColors.darkNavy,
              fontWeight: isBoldValue ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScopeOfWorkCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Scope of work',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 15.5.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.darkNavy,
            ),
          ),
          10.verticalSpace,
          Text(
            _displayScope,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.5.sp,
              color: const Color(0xFF5D6B7C),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerNoteCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Customer note',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 15.5.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.darkNavy,
            ),
          ),
          10.verticalSpace,
          Text(
            _displayCustomerNote,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.5.sp,
              color: const Color(0xFF5D6B7C),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistCard() {
    final items = _detail?.checklist ?? const [];
    final doneCount = items.where((item) => item.done).length;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 8.h),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Checklist',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 15.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkNavy,
                ),
              ),
              if (_isCompleted && items.isNotEmpty)
                Text(
                  '$doneCount/${items.length} done',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F7645),
                  ),
                ),
            ],
          ),
          8.verticalSpace,
          ...items.map((item) {
            final isBusy = _togglingItemIds.contains(item.id);
            return InkWell(
              onTap: (_isCompleted || isBusy)
                  ? null
                  : () => _toggleChecklistItem(item),
              borderRadius: BorderRadius.circular(10.r),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                child: Row(
                  children: [
                    Container(
                      width: 22.w,
                      height: 22.w,
                      decoration: BoxDecoration(
                        color: item.done
                            ? AppColors.primaryBlue
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(6.r),
                        border: Border.all(
                          color: item.done
                              ? AppColors.primaryBlue
                              : const Color(0xFFC5D0DE),
                          width: 1.5,
                        ),
                      ),
                      child: isBusy
                          ? Padding(
                              padding: EdgeInsets.all(4.w),
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primaryBlue,
                              ),
                            )
                          : (item.done
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 16.w,
                                  color: AppColors.white,
                                )
                              : null),
                    ),
                    12.horizontalSpace,
                    Expanded(
                      child: Text(
                        item.label,
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.darkNavy,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _openPartsUsedScreen() async {
    final cust = _displayCustomer;
    final link = _resolveStopLink();
    final result = await Navigator.of(context).pushNamed(
      Routes.shoppingList,
      arguments: {
        if (link.stopId != null && link.stopId!.isNotEmpty) 'stopId': link.stopId,
        if (link.visitId != null && link.visitId!.isNotEmpty)
          'visitId': link.visitId,
        if (_hasWorkOrderId) 'workOrderId': _effectiveWorkOrderId,
        if (cust != null && cust.trim().isNotEmpty)
          'customerName': cust.trim(),
        if (_selectedShoppingItems.isNotEmpty)
          'initialSelectedItems': _selectedShoppingItems,
      },
    );
    if (!mounted) return;
    if (result is ShoppingListPopResult) {
      final hasStop =
          (result.stopId ?? link.stopId)?.trim().isNotEmpty ?? false;
      final matched = _matchingInstalledShoppingItems(
        result.items,
        hasStopScope: hasStop,
        toggledIds: {..._toggledShoppingItemIds, ...result.toggledItemIds},
      );
      setState(() {
        _toggledShoppingItemIds
          ..clear()
          ..addAll(
            matched.map((e) => e.id?.trim() ?? '').where((id) => id.isNotEmpty),
          );
        _selectedShoppingItems = matched;
        _fallbackPartsUsed = _partsFromDtos(matched);
      });
      if (_effectiveWorkOrderId.isNotEmpty) {
        GetIt.I.get<StorageService>().saveWorkOrderSelectedParts(
              _effectiveWorkOrderId,
              matched.map((e) => e.toJson()).toList(),
            );
      }
    }
    if (_hasWorkOrderId) {
      await _fetchWorkOrderDetail(
        showFullLoader: false,
        preserveFallbackIfServerEmpty: result is ShoppingListPopResult,
      );
    }
  }

  String _formatPartQty(TechnicianWorkOrderPartItem part) {
    final qty = part.quantity;
    final unit = part.unit?.trim() ?? '';
    if (qty == null) return unit;
    final qtyStr = qty % 1 == 0 ? qty.toInt().toString() : qty.toString();
    if (unit.isNotEmpty) return '$qtyStr $unit';
    return '×$qtyStr';
  }

  Widget _buildPartsUsedCard(BuildContext context) {
    final count = _displayPartsCount;
    final parts = _effectivePartsUsed;
    final partsSubtitle = (!_isCompleted && parts.isNotEmpty)
        ? parts
            .map((p) => p.quantity != null ? '${p.name} ×${p.quantity}' : p.name)
            .join(' · ')
        : null;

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
          onTap: _isCompleted ? null : _openPartsUsedScreen,
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42.w,
                      height: 42.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDF4FE),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          AppAssets.icShoppingList,
                          width: 20.w,
                          height: 20.w,
                          colorFilter: const ColorFilter.mode(
                            AppColors.primaryBlue,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                    14.horizontalSpace,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Parts used',
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkNavy,
                            ),
                          ),
                          if (partsSubtitle != null &&
                              partsSubtitle.isNotEmpty) ...[
                            2.verticalSpace,
                            Text(
                              partsSubtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 12.sp,
                                color: const Color(0xFF7D8A99),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Text(
                      count == 1 ? '1 item' : '$count items',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 13.5.sp,
                        color: const Color(0xFF7D8A99),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (!_isCompleted) ...[
                      6.horizontalSpace,
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 22.w,
                        color: const Color(0xFF9AA5B5),
                      ),
                    ],
                  ],
                ),
                if (_isCompleted && parts.isNotEmpty) ...[
                  12.verticalSpace,
                  const Divider(height: 1, color: Color(0xFFF0F3F6)),
                  8.verticalSpace,
                  ...parts.map((part) {
                    final qtyText = _formatPartQty(part);
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 5.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              part.name,
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.darkNavy,
                              ),
                            ),
                          ),
                          if (qtyText.isNotEmpty) ...[
                            12.horizontalSpace,
                            Text(
                              qtyText,
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF5D6B7C),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotosSection() {
    final photos = _detail?.photos ?? const [];
    final requiredCount = _detail?.photosRequired ?? 0;
    final canAdd = (_detail?.canAddPhoto ?? true) && !_isCompleted && _hasWorkOrderId;

    String token = '';
    if (GetIt.I.isRegistered<StorageService>()) {
      token = GetIt.I.get<StorageService>().authToken;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (requiredCount > 0 && !_isCompleted) ...[
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: Text(
              'Photos (${photos.length}/$requiredCount required)',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: photos.length >= requiredCount
                    ? const Color(0xFF0F7645)
                    : const Color(0xFFB57008),
              ),
            ),
          ),
        ] else if (_isCompleted && photos.isNotEmpty) ...[
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: Text(
              'Photos (${photos.length})',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 15.5.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.darkNavy,
              ),
            ),
          ),
        ],
        Wrap(
          spacing: 12.w,
          runSpacing: 12.h,
          children: [
            ...photos.map((photo) {
              final rawUrl = photo.url ?? '';
              final resolved = _resolvePhotoUrl(rawUrl);
              return InkWell(
                onTap: () => _openPhotoPreview(rawUrl),
                borderRadius: BorderRadius.circular(16.r),
                child: Container(
                  width: 148.w,
                  height: 96.h,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14102A50),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Image.network(
                    resolved,
                    fit: BoxFit.cover,
                    headers: token.isNotEmpty && !resolved.contains('/storage/local/')
                        ? {'Authorization': 'Bearer $token'}
                        : null,
                    errorBuilder: (_, __, ___) => Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.textGrey,
                        size: 24.w,
                      ),
                    ),
                  ),
                ),
              );
            }),

            if (_pendingLocalPhoto != null)
              InkWell(
                onTap: _isUploadingPhoto ? null : _uploadPendingPhoto,
                borderRadius: BorderRadius.circular(16.r),
                child: Container(
                  width: 148.w,
                  height: 96.h,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14102A50),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(_pendingLocalPhoto!, fit: BoxFit.cover),
                      Container(
                        color: Colors.black.withValues(alpha: 0.35),
                        child: Center(
                          child: _isUploadingPhoto
                              ? const CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                )
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.refresh_rounded,
                                      color: Colors.white,
                                      size: 24.w,
                                    ),
                                    4.verticalSpace,
                                    Text(
                                      'Tap to retry',
                                      style: TextStyle(
                                        fontFamily: AppTypography.poppinsFont,
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            if (canAdd)
              InkWell(
                onTap: _isUploadingPhoto ? null : _showPhotoSourcePicker,
                borderRadius: BorderRadius.circular(16.r),
                child: Container(
                  width: photos.isEmpty && _pendingLocalPhoto == null
                      ? double.infinity
                      : 148.w,
                  height: 96.h,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: const Color(0xFFCCE1FD),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.camera_alt_outlined,
                        size: 26.w,
                        color: AppColors.primaryBlue,
                      ),
                      6.verticalSpace,
                      Text(
                        'Add photo',
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildCompletionNoteCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Completion note',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 15.5.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.darkNavy,
            ),
          ),
          10.verticalSpace,
          TextField(
            controller: _noteController,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.5.sp,
              color: AppColors.darkNavy,
            ),
            decoration: InputDecoration(
              hintText: 'What did you complete or replace?',
              hintStyle: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 13.sp,
                color: const Color(0xFF9AA5B5),
              ),
              filled: true,
              fillColor: const Color(0xFFF7FAFC),
              contentPadding: EdgeInsets.all(12.w),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: AppColors.primaryBlue),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadOnlyCompletionNoteCard(String note) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Completion note',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 15.5.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.darkNavy,
            ),
          ),
          10.verticalSpace,
          Text(
            note,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.5.sp,
              color: const Color(0xFF5D6B7C),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedFooter() {
    final completedAtText = _formatCompletedAt(_detail?.completedAt);
    final label = completedAtText.isNotEmpty
        ? 'Completed on $completedAtText · Read-only record'
        : 'Completed · Read-only record';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF8F0),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_rounded,
            size: 18.w,
            color: const Color(0xFF0F7645),
          ),
          8.horizontalSpace,
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F7645),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMarkCompleteButton(BuildContext context) {
    final blocker = _completionBlockerMessage;
    final isEnabled =
        _hasWorkOrderId && !_isCompleted && !_isCompleting && !_isUploadingPhoto && blocker == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (blocker != null && !_isCompleted) ...[
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: Text(
              blocker,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFFB57008),
              ),
            ),
          ),
        ],
        SizedBox(
          width: double.infinity,
          height: 52.h,
          child: ElevatedButton(
            onPressed: _hasWorkOrderId
                ? (isEnabled ? _markComplete : null)
                : () => Navigator.of(context).maybePop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              disabledBackgroundColor: const Color(0xFFD9E2EC),
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26.r),
              ),
            ),
            child: _isCompleting
                ? SizedBox(
                    width: 20.w,
                    height: 20.w,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.white,
                    ),
                  )
                : Text(
                    _isCompleted ? 'Completed' : 'Mark Complete',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 15.5.sp,
                      fontWeight: FontWeight.w700,
                      color: (_hasWorkOrderId && !isEnabled)
                          ? const Color(0xFF98A6B8)
                          : AppColors.white,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
