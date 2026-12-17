import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_equipment_event_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_equipment_detail_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_detail_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/presentation/service/toast.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';

/// Screen: "T18 · Customer sign-off"
/// Displays:
/// - Header Bar: Circular back button and "Customer sign-off" title
/// - Instruction caption: "Ask the customer to sign below — drag inside the box."
/// - Signature Box: Large rounded canvas box with drawing capability
/// - Customer name (optional) input field with user icon prefix
/// - Clear button (white pill) & Skip button (white pill)
/// - Accept Signature button (full-width primary blue pill)
///
/// On Accept Signature:
/// 1. POST /api/mob/technician/uploads (purpose: signature, mimeType: image/png)
/// 2. PUT {uploadUrl} (PNG bytes, no Authorization header)
/// 3. Keeps storageKey + optional signatureName in session & navigates to T19.
class TechCustomerSignOffScreen extends StatefulWidget {
  final String? visitId;
  final String? etag;
  final String? customerName;
  final TechnicianVisitDetailData? visitData;

  const TechCustomerSignOffScreen({
    super.key,
    this.visitId,
    this.etag,
    this.customerName,
    this.visitData,
  });

  @override
  State<TechCustomerSignOffScreen> createState() =>
      _TechCustomerSignOffScreenState();
}

class _TechCustomerSignOffScreenState extends State<TechCustomerSignOffScreen> {
  final GlobalKey _signatureBoxKey = GlobalKey();
  final TextEditingController _nameController = TextEditingController();
  final List<Offset?> _points = [];

  bool _isUploading = false;
  String? _pendingClientUuid;
  String? _pendingIdempotencyKey;
  TechnicianUploadUrlData? _cachedUploadData;

  String get _effectiveVisitId =>
      widget.visitId?.trim().isNotEmpty == true
          ? widget.visitId!.trim()
          : (widget.visitData?.id?.trim() ?? '');

  String get _resolvedCustomerName {
    final direct = widget.customerName?.trim();
    if (direct != null && direct.isNotEmpty) return direct;
    final fromVisit = widget.visitData?.customer?.name?.trim();
    if (fromVisit != null && fromVisit.isNotEmpty) return fromVisit;
    final id = _effectiveVisitId;
    if (id.isNotEmpty && GetIt.I.isRegistered<StorageService>()) {
      final fromSession = GetIt.I
          .get<StorageService>()
          .getVisitSession(id)
          ?.visitDetail
          ?.customer
          ?.name
          ?.trim();
      if (fromSession != null && fromSession.isNotEmpty) return fromSession;
    }
    return 'Alicia';
  }

  bool get _hasDrawnSignature => _points.any((p) => p != null);

  @override
  void initState() {
    super.initState();
    final id = _effectiveVisitId;
    if (id.isNotEmpty && GetIt.I.isRegistered<StorageService>()) {
      final session = GetIt.I.get<StorageService>().getVisitSession(id);
      final savedName = session?.signatureName?.trim();
      if (savedName != null && savedName.isNotEmpty) {
        _nameController.text = savedName;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _appendSignaturePoint(Offset localPosition, {bool resetUpload = false}) {
    if (_isUploading) return;
    final box =
        _signatureBoxKey.currentContext?.findRenderObject() as RenderBox?;
    final clamped = (box != null && box.hasSize)
        ? Offset(
            localPosition.dx.clamp(0.0, box.size.width),
            localPosition.dy.clamp(0.0, box.size.height),
          )
        : localPosition;

    setState(() {
      if (resetUpload) {
        _invalidateUploadRetryState();
      }
      _points.add(clamped);
    });
  }

  void _endSignatureStroke() {
    if (_isUploading) return;
    setState(() {
      _points.add(null);
    });
  }

  void _invalidateUploadRetryState() {
    _pendingClientUuid = null;
    _pendingIdempotencyKey = null;
    _cachedUploadData = null;
  }

  void _clearSignature() {
    if (_isUploading) return;
    setState(() {
      _points.clear();
      _nameController.clear();
      _invalidateUploadRetryState();
    });
  }

  TechnicianRoutesRepo _createRepo() =>
      TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl());

  Future<TechnicianUploadUrlResModel> _requestSignatureUploadUrl({
    required String clientUuid,
    required String idempotencyKey,
  }) {
    if (GetIt.I.isRegistered<GetTechnicianUploadUrl>()) {
      return GetIt.I.get<GetTechnicianUploadUrl>()(
        purpose: 'signature',
        mimeType: 'image/png',
        clientUuid: clientUuid,
        idempotencyKey: idempotencyKey,
      );
    }
    return _createRepo().getTechnicianUploadUrl(
      purpose: 'signature',
      mimeType: 'image/png',
      clientUuid: clientUuid,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<void> _uploadSignatureToSignedUrl({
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

  bool _hasUsableUploadUrl(TechnicianUploadUrlData? data) {
    if (data == null) return false;
    final url = data.uploadUrl?.trim() ?? '';
    final key = data.storageKey?.trim() ?? '';
    if (url.isEmpty || key.isEmpty) return false;
    final rawExpiry = data.expiresAt?.trim();
    if (rawExpiry == null || rawExpiry.isEmpty) return true;
    final parsed = DateTime.tryParse(rawExpiry);
    if (parsed == null) return true;
    return parsed.isAfter(DateTime.now().toUtc().add(const Duration(seconds: 15)));
  }

  Future<Uint8List> _renderSignaturePngBytes() async {
    final box =
        _signatureBoxKey.currentContext?.findRenderObject() as RenderBox?;
    final logicalSize = (box != null && box.hasSize && !box.size.isEmpty)
        ? box.size
        : Size(320.w, 240.h);
    const double pixelRatio = 2.0;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(pixelRatio, pixelRatio);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, logicalSize.width, logicalSize.height),
      Paint()..color = AppColors.white,
    );
    _SignaturePainter(points: _points).paint(canvas, logicalSize);

    final picture = recorder.endRecording();
    final ui.Image image = await picture.toImage(
      (logicalSize.width * pixelRatio).round(),
      (logicalSize.height * pixelRatio).round(),
    );
    try {
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw const ApiException('Unable to encode signature image.');
      }
      return byteData.buffer.asUint8List();
    } finally {
      image.dispose();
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

  Future<void> _onAcceptSignature() async {
    if (_isUploading) return;
    if (!_hasDrawnSignature) {
      _showToast(
        'Please ask the customer to sign inside the box, or tap Skip.',
        isError: true,
      );
      return;
    }

    setState(() => _isUploading = true);
    try {
      final pngBytes = await _renderSignaturePngBytes();
      final clientUuid = _pendingClientUuid ??= ApiService.generateUuidV4();
      final idempotencyKey =
          _pendingIdempotencyKey ??= ApiService.generateUuidV4();

      TechnicianUploadUrlData? uploadData = _cachedUploadData;
      if (!_hasUsableUploadUrl(uploadData)) {
        final urlRes = await _requestSignatureUploadUrl(
          clientUuid: clientUuid,
          idempotencyKey: idempotencyKey,
        );
        if (urlRes.success == false) {
          throw ApiException(
            urlRes.message ?? 'Unable to prepare signature upload.',
          );
        }
        uploadData = urlRes.data;
        if (uploadData == null ||
            (uploadData.uploadUrl?.trim().isEmpty ?? true) ||
            (uploadData.storageKey?.trim().isEmpty ?? true)) {
          throw const ApiException('Unable to prepare signature upload.');
        }
        _cachedUploadData = uploadData;
      }

      final maxBytes = uploadData!.maxBytes;
      if (maxBytes != null && pngBytes.length > maxBytes) {
        throw ApiException(
          'Signature exceeds max upload size (${(maxBytes / (1024 * 1024)).toStringAsFixed(0)} MB).',
        );
      }

      final uploadUrl = uploadData.uploadUrl!.trim();
      final storageKey = uploadData.storageKey!.trim();
      final headers = Map<String, String>.from(uploadData.headers);
      if (!headers.containsKey('Content-Type') &&
          !headers.containsKey('content-type')) {
        headers['Content-Type'] = 'image/png';
      }

      await _uploadSignatureToSignedUrl(
        uploadUrl: uploadUrl,
        bytes: pngBytes,
        headers: headers,
      );

      final trimmedName = _nameController.text.trim();
      final visitId = _effectiveVisitId;
      if (visitId.isNotEmpty && GetIt.I.isRegistered<StorageService>()) {
        GetIt.I.get<StorageService>().saveVisitSignatureSession(
              visitId,
              storageKey: storageKey,
              name: trimmedName,
              skipped: false,
            );
      }

      if (!mounted) return;
      _navigateToCompleteJob(
        signatureStorageKey: storageKey,
        signatureName: trimmedName.isNotEmpty ? trimmedName : null,
        signatureSkipped: false,
      );
    } catch (e) {
      if (e is ApiException && (e.statusCode == 403 || e.statusCode == 410)) {
        _cachedUploadData = null;
        _pendingIdempotencyKey = ApiService.generateUuidV4();
      }
      final msg = e is ApiException
          ? e.message
          : 'Unable to upload signature. Please try again.';
      _showToast(msg, isError: true);
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  void _onSkipSignature() {
    if (_isUploading) return;
    final visitId = _effectiveVisitId;
    if (visitId.isNotEmpty && GetIt.I.isRegistered<StorageService>()) {
      GetIt.I.get<StorageService>().saveVisitSignatureSession(
            visitId,
            storageKey: null,
            name: null,
            skipped: true,
          );
    }
    _navigateToCompleteJob(
      signatureStorageKey: null,
      signatureName: null,
      signatureSkipped: true,
    );
  }

  void _navigateToCompleteJob({
    required String? signatureStorageKey,
    required String? signatureName,
    required bool signatureSkipped,
  }) {
    Navigator.of(context).pushNamed(
      Routes.techCompleteJob,
      arguments: <String, dynamic>{
        'visitId': _effectiveVisitId,
        'etag': widget.etag,
        'customerName': _resolvedCustomerName,
        'visitData': widget.visitData,
        'signatureStorageKey': signatureStorageKey,
        'signatureName': signatureName,
        'signatureSkipped': signatureSkipped,
      },
    );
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

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Subtitle caption
                    Text(
                      'Ask the customer to sign below — drag inside the box.',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF7D8A99),
                      ),
                    ),
                    14.verticalSpace,

                    // Signature Drawing Box
                    _buildSignatureBox(),
                    16.verticalSpace,

                    // Customer name (optional) Field
                    _buildNameInputField(),
                    20.verticalSpace,

                    // Clear & Skip Action Buttons Row
                    _buildClearSkipRow(),
                    16.verticalSpace,

                    // Accept Signature Button
                    _buildAcceptSignatureButton(),
                    24.verticalSpace,
                  ],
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
              onTap: _isUploading ? null : () => Navigator.of(context).maybePop(),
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
            'Customer sign-off',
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

  Widget _buildSignatureBox() {
    return Container(
      width: double.infinity,
      height: 240.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22.r),
        child: GestureDetector(
          key: _signatureBoxKey,
          behavior: HitTestBehavior.opaque,
          onPanStart: (DragStartDetails details) =>
              _appendSignaturePoint(details.localPosition, resetUpload: true),
          onPanUpdate: (DragUpdateDetails details) =>
              _appendSignaturePoint(details.localPosition),
          onPanEnd: (_) => _endSignatureStroke(),
          child: CustomPaint(
            painter: _SignaturePainter(points: _points),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }

  Widget _buildNameInputField() {
    return Container(
      width: double.infinity,
      height: 52.h,
      padding: EdgeInsets.symmetric(horizontal: 18.w),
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
      child: Row(
        children: [
          Icon(
            Icons.person_outline_rounded,
            size: 20.w,
            color: const Color(0xFF7D8A99),
          ),
          12.horizontalSpace,
          Expanded(
            child: TextField(
              controller: _nameController,
              enabled: !_isUploading,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 14.5.sp,
                color: AppColors.darkNavy,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'Customer name (optional)',
                hintStyle: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 14.sp,
                  color: const Color(0xFF7D8A99),
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClearSkipRow() {
    return Row(
      children: [
        // Clear Button
        Expanded(
          child: Container(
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
                onTap: _isUploading ? null : _clearSignature,
                borderRadius: BorderRadius.circular(26.r),
                child: Center(
                  child: Text(
                    'Clear',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 15.5.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkNavy,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        14.horizontalSpace,

        // Skip Button
        Expanded(
          child: Container(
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
                onTap: _isUploading ? null : _onSkipSignature,
                borderRadius: BorderRadius.circular(26.r),
                child: Center(
                  child: Text(
                    'Skip',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 15.5.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkNavy,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAcceptSignatureButton() {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: ElevatedButton(
        onPressed: _isUploading ? null : _onAcceptSignature,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.primaryBlue.withValues(alpha: 0.7),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26.r),
          ),
        ),
        child: _isUploading
            ? SizedBox(
                width: 22.w,
                height: 22.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.white,
                ),
              )
            : Text(
                'Accept Signature',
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

class _SignaturePainter extends CustomPainter {
  final List<Offset?> points;

  _SignaturePainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1B314B)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.0;

    for (int i = 0; i < points.length; i++) {
      final current = points[i];
      if (current == null) continue;
      final next = (i + 1 < points.length) ? points[i + 1] : null;
      if (next != null) {
        canvas.drawLine(current, next, paint);
      } else if (i == 0 || points[i - 1] == null) {
        canvas.drawCircle(current, 1.5, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) {
    return oldDelegate.points != points;
  }
}
