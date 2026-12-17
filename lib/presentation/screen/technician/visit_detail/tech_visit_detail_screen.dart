import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/domain/interactor/technician_customer_visits_interactor.dart';
import 'package:flutter_skeleton/domain/interactor/technician_visit_report_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_customer_visits_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_report_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'widgets/tech_visit_detail_header_bar.dart';

/// Screen: "T21 · Visit report" ("Visit · 28 Jul")
/// Loads GET /api/mob/technician/visits/{id}/report when visitId is provided,
/// or resolves the latest visitId for customerId before fetching the report.
class TechVisitDetailScreen extends StatefulWidget {
  final String? visitId;
  final String? customerId;
  final String? customerName;
  final bool isTodayDoneView;
  final String visitDate;
  final String technicianName;
  final String onSiteDuration;
  final List<String> readings;
  final String chemicalsAdded;

  const TechVisitDetailScreen({
    super.key,
    this.visitId,
    this.customerId,
    this.customerName,
    this.isTodayDoneView = false,
    this.visitDate = '28 Jul',
    this.technicianName = 'Ray Delgado',
    this.onSiteDuration = '24 min',
    this.readings = const ['FC 3.0', 'pH 7.4', 'TA 90', 'Salt 3150'],
    this.chemicalsAdded = 'Chlorine tabs ×3 · Soda ash 2 lb',
  });

  /// Common navigator helper used by Customer Service History, Start the Job
  /// ("Last visit"), and Dashboard stops so all flows open the same API-backed screen.
  static Future<T?> open<T>(
    BuildContext context, {
    String? visitId,
    String? customerId,
    String? customerName,
    bool isTodayDoneView = false,
    String visitDate = 'Last visit',
    String technicianName = 'Technician',
  }) {
    final trimmedVisitId = visitId?.trim();
    final trimmedCustomerId = customerId?.trim();
    final trimmedCustomerName = customerName?.trim();
    return Navigator.of(context).pushNamed<T>(
      Routes.techVisitDetail,
      arguments: {
        if (trimmedVisitId != null && trimmedVisitId.isNotEmpty)
          'visitId': trimmedVisitId,
        if (trimmedCustomerId != null && trimmedCustomerId.isNotEmpty)
          'customerId': trimmedCustomerId,
        if (trimmedCustomerName != null && trimmedCustomerName.isNotEmpty)
          'customerName': trimmedCustomerName,
        if (isTodayDoneView) 'isTodayDoneView': true,
        'visitDate': visitDate,
        'technicianName': technicianName,
      },
    );
  }

  @override
  State<TechVisitDetailScreen> createState() => _TechVisitDetailScreenState();
}

class _TechVisitDetailScreenState extends State<TechVisitDetailScreen> {
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _errorMessage;
  TechnicianVisitReportData? _report;
  String? _resolvedVisitId;
  int _reqSeq = 0;

  String? _cleanId(String? raw) {
    final trimmed = raw?.trim();
    return (trimmed != null && trimmed.isNotEmpty) ? trimmed : null;
  }

  String? get _trimmedCustomerId => _cleanId(widget.customerId);

  bool get _hasApiSource =>
      (_resolvedVisitId != null && _resolvedVisitId!.isNotEmpty) ||
      _trimmedCustomerId != null;

  @override
  void initState() {
    super.initState();
    _resolvedVisitId = _cleanId(widget.visitId);
    if (_hasApiSource) {
      _fetchVisitReport(showFullLoader: true);
    }
  }

  Future<TechnicianVisitReportResModel> _callGetVisitReport(String visitId) {
    if (GetIt.I.isRegistered<GetTechnicianVisitReport>()) {
      return GetIt.I.get<GetTechnicianVisitReport>()(visitId);
    }
    return TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
        .getVisitReport(visitId);
  }

  Future<TechnicianCustomerVisitsResModel> _callGetCustomerVisits(
    String customerId,
  ) {
    if (GetIt.I.isRegistered<GetTechnicianCustomerVisits>()) {
      return GetIt.I.get<GetTechnicianCustomerVisits>()(
        customerId: customerId,
        range: 'last4',
        limit: 1,
      );
    }
    return TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
        .getCustomerVisits(
      customerId: customerId,
      range: 'last4',
      limit: 1,
    );
  }

  Future<void> _fetchVisitReport({bool showFullLoader = false}) async {
    var visitId = _resolvedVisitId;
    final customerId = _trimmedCustomerId;
    if (visitId == null && customerId == null) return;

    final reqSeq = ++_reqSeq;
    if (showFullLoader || !_hasLoaded) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      if (visitId == null && customerId != null) {
        final historyRes = await _callGetCustomerVisits(customerId);
        if (!mounted || reqSeq != _reqSeq) return;
        final visits = historyRes.data?.visits ?? const [];
        if (visits.isNotEmpty) {
          visitId = _cleanId(visits.first.visitId);
          _resolvedVisitId = visitId;
        }
        if (visitId == null) {
          setState(() {
            _isLoading = false;
            if (!_hasLoaded) {
              _errorMessage = 'No completed visit found.';
            }
          });
          return;
        }
      }

      final res = await _callGetVisitReport(visitId!);
      if (!mounted || reqSeq != _reqSeq) return;
      if (res.success == false || res.data == null) {
        final msg = (res.message?.trim().isNotEmpty ?? false)
            ? res.message!.trim()
            : 'Unable to load visit report.';
        setState(() {
          _isLoading = false;
          if (!_hasLoaded) {
            _errorMessage = msg;
          }
        });
        if (_hasLoaded) {
          _showSnackBar(msg);
        }
        return;
      }

      setState(() {
        _report = res.data;
        _hasLoaded = true;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted || reqSeq != _reqSeq) return;
      final message = _extractErrorMessage(e);
      setState(() {
        _isLoading = false;
        if (!_hasLoaded) {
          _errorMessage = message;
        }
      });
      if (_hasLoaded) {
        _showSnackBar(message);
      }
    }
  }

  String _extractErrorMessage(Object error) {
    if (error is ApiException) return error.message;
    if (error is HttpException) return error.message;
    if (error is SocketException) return 'Internet not connected';
    return 'Unable to load visit report.';
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  String _resolveCustomerDisplayName() {
    final direct = widget.customerName?.trim();
    if (direct != null && direct.isNotEmpty) return direct;
    final fromReport = _report?.customerName?.trim();
    if (fromReport != null && fromReport.isNotEmpty) return fromReport;
    final fromSignature = _report?.signature?.name?.trim();
    if (fromSignature != null && fromSignature.isNotEmpty) return fromSignature;
    return 'Visit';
  }

  String _customerFirstName({List<String>? fallbackEmails}) {
    final name = _resolveCustomerDisplayName();
    if (name != 'Visit' && name.isNotEmpty) {
      return name.split(RegExp(r'\s+')).first;
    }
    if (fallbackEmails != null && fallbackEmails.isNotEmpty) {
      return fallbackEmails.join(', ');
    }
    return 'customer';
  }

  String _formatHeaderDate() {
    final raw = _report?.date?.trim() ?? '';
    if (raw.isNotEmpty) {
      try {
        final parsed = DateTime.parse(raw).toLocal();
        return DateFormat('d MMM').format(parsed);
      } catch (_) {}
    }
    final fallback = widget.visitDate.trim();
    return fallback.isNotEmpty ? fallback : '—';
  }

  String _formatHeaderTitle() {
    if (widget.isTodayDoneView) {
      final dateLabel = widget.visitDate.trim().isNotEmpty
          ? widget.visitDate.trim()
          : 'Today';
      return '${_resolveCustomerDisplayName()} · $dateLabel';
    }
    return 'Visit · ${_formatHeaderDate()}';
  }

  String _formatClockTime(String? rawIso) {
    final trimmed = rawIso?.trim() ?? '';
    if (trimmed.isEmpty) return '—';
    try {
      final parsed = DateTime.parse(trimmed).toLocal();
      return DateFormat('h:mm a').format(parsed).toLowerCase();
    } catch (_) {
      return trimmed;
    }
  }

  String _formatTechnicianName() {
    if (_hasLoaded) {
      final name = _report?.technicianName?.trim() ?? '';
      return name.isNotEmpty ? name : '—';
    }
    return widget.technicianName;
  }

  String _formatOnSiteDuration() {
    if (_hasLoaded) {
      final mins = _report?.onSiteMinutes;
      if (mins != null) return '$mins min';
      final arrived = _report?.arrivedAt?.trim();
      final completed = _report?.completedAt?.trim();
      if (arrived != null &&
          arrived.isNotEmpty &&
          completed != null &&
          completed.isNotEmpty) {
        try {
          final start = DateTime.parse(arrived);
          final end = DateTime.parse(completed);
          final diff = end.difference(start).inMinutes;
          return '${diff < 0 ? 0 : diff} min';
        } catch (_) {}
      }
      return '—';
    }
    return widget.onSiteDuration;
  }

  String _shortReadingLabel(String? code, String? label) {
    final normalizedCode =
        (code ?? '').trim().toLowerCase().replaceAll(RegExp(r'[\s-]+'), '_');
    switch (normalizedCode) {
      case 'free_chlorine':
      case 'fc':
        return 'FC';
      case 'total_chlorine':
      case 'tc':
        return 'TC';
      case 'combined_chlorine':
      case 'cc':
        return 'CC';
      case 'ph':
        return 'pH';
      case 'total_alkalinity':
      case 'alkalinity':
      case 'ta':
        return 'TA';
      case 'calcium_hardness':
      case 'hardness':
      case 'ch':
        return 'CH';
      case 'cyanuric_acid':
      case 'cya':
      case 'stabilizer':
        return 'CYA';
      case 'salt':
      case 'salinity':
        return 'Salt';
      case 'temperature':
      case 'temperature_f':
      case 'water_temp':
      case 'temp':
        return 'Temp';
      case 'phosphates':
      case 'phosphate':
        return 'Phosphates';
      case 'tds':
        return 'TDS';
      case 'orp':
        return 'ORP';
      case 'lsi':
        return 'LSI';
    }

    final trimmedLabel = label?.trim() ?? '';
    if (trimmedLabel.isNotEmpty) {
      final lowerLabel = trimmedLabel.toLowerCase();
      if (lowerLabel == 'free chlorine') return 'FC';
      if (lowerLabel == 'total chlorine') return 'TC';
      if (lowerLabel == 'total alkalinity') return 'TA';
      if (lowerLabel == 'calcium hardness') return 'CH';
      if (lowerLabel == 'cyanuric acid') return 'CYA';
      return trimmedLabel;
    }
    return code?.trim() ?? '';
  }

  String _formatReadingValue(num? value) {
    if (value == null) return '—';
    if (value is int) return value.toString();
    final rounded = double.parse(value.toStringAsFixed(2));
    return rounded.toString();
  }

  String _formatQuantity(num? quantity) {
    if (quantity == null) return '';
    final d = quantity.toDouble();
    if ((d - d.roundToDouble()).abs() < 0.0001) {
      return d.round().toString();
    }
    return double.parse(d.toStringAsFixed(2)).toString();
  }

  String _formatChemicalsText() {
    if (!_hasLoaded) return widget.chemicalsAdded;
    final items = _report?.chemicalsAdded ?? const [];
    if (items.isEmpty) return 'None recorded';

    final formatted = <String>[];
    for (final chem in items) {
      final name = chem.name?.trim() ?? '';
      if (name.isEmpty) continue;
      final qty = _formatQuantity(chem.quantity);
      final unit = chem.unit?.trim() ?? '';
      if (qty.isEmpty && unit.isEmpty) {
        formatted.add(name);
      } else if (unit.isEmpty) {
        formatted.add('$name ×$qty');
      } else {
        final parts = [name, qty, unit].where((p) => p.isNotEmpty).toList();
        formatted.add(parts.join(' '));
      }
    }
    return formatted.isEmpty ? 'None recorded' : formatted.join(' · ');
  }

  String _formatEmailDate(String? rawDate) {
    final trimmed = rawDate?.trim() ?? '';
    if (trimmed.isEmpty) return '';
    try {
      final parsed = DateTime.parse(trimmed).toLocal();
      return DateFormat('d MMM, h:mm a').format(parsed);
    } catch (_) {
      return trimmed;
    }
  }

  Future<void> _openExternalUrl(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) {
      _showSnackBar('Invalid report link.');
      return;
    }
    try {
      final launched =
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        _showSnackBar('Could not open link.');
      }
    } catch (_) {
      _showSnackBar('Could not open link.');
    }
  }

  void _showPhotoDialog(VisitReportPhotoItem photo) {
    final url = photo.url?.trim() ?? '';
    if (url.isEmpty) return;

    if ((photo.kind ?? '').toLowerCase() == 'video') {
      _openExternalUrl(url);
      return;
    }

    final subject = (photo.subject?.trim().isNotEmpty ?? false)
        ? photo.subject!.trim()
        : 'Photo';

    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.all(16.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: Stack(
            children: [
              InteractiveViewer(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: 0.72.sh),
                  child: Image.network(
                    url,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Padding(
                      padding: EdgeInsets.all(32.w),
                      child: const Center(
                        child: Text(
                          'Unable to load image.',
                          style: TextStyle(color: AppColors.white),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10.h,
                left: 12.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    subject,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8.h,
                right: 8.w,
                child: IconButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  icon: const Icon(Icons.close, color: AppColors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showLoader = _hasApiSource && _isLoading && !_hasLoaded;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Header bar with back button and centered title
            TechVisitDetailHeaderBar(
              title: _formatHeaderTitle(),
              onBack: () => Navigator.of(context).maybePop(),
            ),

            /// Body content
            Expanded(
              child: showLoader
                  ? const FullScreenLoader()
                  : (_errorMessage != null && !_hasLoaded)
                      ? _buildErrorState(_errorMessage!)
                      : _buildBodyContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 14.sp,
                color: const Color(0xFF64748B),
              ),
            ),
            16.verticalSpace,
            ElevatedButton(
              onPressed: () => _fetchVisitReport(showFullLoader: true),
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

  Widget _buildBodyContent() {
    final rawNote = _report?.note?.trim();
    final note = (!_hasLoaded && widget.isTodayDoneView)
        ? 'Brushed walls and steps, emptied both baskets, cleaned the salt cell. Water is clear.'
        : rawNote;
    final hasNote = note != null && note.isNotEmpty;
    final installedItems = (_report?.itemsInstalled ??
            const <VisitReportInstalledItem>[])
        .where((item) => (item.name?.trim().isNotEmpty ?? false))
        .toList();
    final customerReport = _report?.customerReport;
    final hasCustomerReport = customerReport != null &&
        (customerReport.reportUrl != null ||
            customerReport.pdfUrl != null ||
            customerReport.emails.isNotEmpty);

    final hasPhotos = !_hasLoaded || (_report?.photos.isNotEmpty ?? false);

    final scrollView = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// 1. Technician & On Site Duration Card
          _buildTechnicianCard(),
          16.verticalSpace,

          /// 2. Photos Row / Grid (hide when visit has no photos)
          if (hasPhotos) ...[
            _buildPhotosSection(),
            16.verticalSpace,
          ],

          /// 3. Readings Card
          _buildReadingsCard(),
          16.verticalSpace,

          /// 4. Chemicals Added Card
          _buildChemicalsAddedCard(),

          /// 5. Job Card & Items Installed Card (Today Done view)
          if (widget.isTodayDoneView) ...[
            16.verticalSpace,
            _buildJobCard(),
            if (!_hasLoaded || installedItems.isNotEmpty) ...[
              16.verticalSpace,
              _buildItemsInstalledCard(installedItems),
            ],
          ],

          /// 6. Optional Note Card (null -> hide)
          if (hasNote) ...[
            16.verticalSpace,
            _buildNoteCard(
              note,
              title: widget.isTodayDoneView
                  ? 'Note for the customer'
                  : "Technician's note",
            ),
          ],

          /// 7. Optional Customer Report Card
          if (widget.isTodayDoneView) ...[
            if (hasCustomerReport || !_hasLoaded) ...[
              16.verticalSpace,
              _buildTodayCustomerReportCard(customerReport),
            ],
          ] else if (hasCustomerReport) ...[
            16.verticalSpace,
            _buildCustomerReportCard(customerReport),
          ],

          if (!widget.isTodayDoneView) ...[
            16.verticalSpace,

            /// Static "Read-only record." footer note
            Text(
              'Read-only record.',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                fontWeight: FontWeight.w400,
                color: AppColors.textGrey,
              ),
            ),
          ],
          24.verticalSpace,
        ],
      ),
    );

    if (_hasApiSource) {
      return RefreshIndicator(
        onRefresh: () => _fetchVisitReport(showFullLoader: false),
        child: scrollView,
      );
    }
    return scrollView;
  }

  Widget _buildTechnicianCard() {
    final tasksTotal = _report?.tasksTotal;
    final tasksDone = _report?.tasksDone ?? 0;

    return _buildCardContainer(
      child: Column(
        children: [
          _buildKeyValueRow('Technician', _formatTechnicianName()),
          12.verticalSpace,
          _buildKeyValueRow('On site', _formatOnSiteDuration()),
          if (!widget.isTodayDoneView &&
              tasksTotal != null &&
              tasksTotal > 0) ...[
            12.verticalSpace,
            _buildKeyValueRow('Tasks', '$tasksDone / $tasksTotal'),
          ],
        ],
      ),
    );
  }

  Widget _buildKeyValueRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
            color: AppColors.textGrey,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 15.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.darkNavy,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhotosSection() {
    if (!_hasLoaded) {
      return _buildBeforeAfterPhotosRow();
    }

    final photos = _report?.photos ?? const [];
    if (photos.isEmpty) {
      return const SizedBox.shrink();
    }

    final rows = <Widget>[];
    for (var i = 0; i < photos.length; i += 2) {
      final left = photos[i];
      final right = i + 1 < photos.length ? photos[i + 1] : null;
      if (rows.isNotEmpty) {
        rows.add(12.verticalSpace);
      }
      rows.add(
        Row(
          children: [
            Expanded(child: _buildPhotoCard(left)),
            14.horizontalSpace,
            Expanded(
              child: right != null
                  ? _buildPhotoCard(right)
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: rows,
    );
  }

  Widget _buildPhotoCard(VisitReportPhotoItem photo) {
    final url = photo.url?.trim() ?? '';
    final subject = (photo.subject?.trim().isNotEmpty ?? false)
        ? photo.subject!.trim()
        : ((photo.kind?.trim().isNotEmpty ?? false)
            ? photo.kind!.trim()
            : 'photo');
    final isVideo = (photo.kind ?? '').toLowerCase() == 'video';

    return GestureDetector(
      onTap: url.isNotEmpty ? () => _showPhotoDialog(photo) : null,
      child: Container(
        height: 112.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          gradient: const LinearGradient(
            colors: [Color(0xFF8BB5E8), Color(0xFF6B9FE0)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A102A50),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (url.isNotEmpty && !isVideo)
                Image.network(
                  url,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (_, __, ___) => Center(
                    child: Icon(
                      Icons.photo_outlined,
                      size: 28.sp,
                      color: AppColors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              if (isVideo)
                Center(
                  child: Icon(
                    Icons.play_circle_fill_rounded,
                    size: 36.sp,
                    color: AppColors.white,
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.55),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Text(
                    subject,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBeforeAfterPhotosRow() {
    return Row(
      children: [
        Expanded(child: _buildStaticPhotoPlaceholder('before')),
        14.horizontalSpace,
        Expanded(child: _buildStaticPhotoPlaceholder('after')),
      ],
    );
  }

  Widget _buildStaticPhotoPlaceholder(String label) {
    return Container(
      height: 100.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF8BB5E8), Color(0xFF6B9FE0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A102A50),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildReadingsCard() {
    final chips = <Widget>[];

    if (_hasLoaded) {
      final apiReadings = _report?.readings ?? const [];
      for (final reading in apiReadings) {
        if (reading.value == null) continue;
        final label = _shortReadingLabel(reading.code, reading.label);
        final val = _formatReadingValue(reading.value);
        final text = label.isNotEmpty ? '$label $val' : val;
        chips.add(
          _buildReadingChip(text, isOutOfRange: reading.isOutOfRange),
        );
      }
    } else {
      for (final reading in widget.readings) {
        chips.add(_buildReadingChip(reading, isOutOfRange: false));
      }
    }

    return _buildCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Readings',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: AppColors.textGrey,
            ),
          ),
          12.verticalSpace,
          if (chips.isEmpty)
            Text(
              'No readings recorded.',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 13.sp,
                fontWeight: FontWeight.w400,
                color: AppColors.textGrey,
              ),
            )
          else
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: chips,
            ),
        ],
      ),
    );
  }

  Widget _buildReadingChip(String text, {required bool isOutOfRange}) {
    final bgColor =
        isOutOfRange ? const Color(0xFFFEE2E2) : const Color(0xFFEBF2FD);
    final textColor =
        isOutOfRange ? const Color(0xFFDC2626) : const Color(0xFF475569);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16.r),
        border: isOutOfRange
            ? Border.all(color: const Color(0xFFFCA5A5), width: 1)
            : null,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: AppTypography.poppinsFont,
          fontSize: 12.sp,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildChemicalsAddedCard() {
    return _buildCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chemicals added',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.darkNavy,
            ),
          ),
          8.verticalSpace,
          Text(
            _formatChemicalsText(),
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.sp,
              fontWeight: FontWeight.w400,
              color: AppColors.textGrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobCard() {
    final arrivedText =
        _hasLoaded ? _formatClockTime(_report?.arrivedAt) : '8:04 am';
    final finishedText = _hasLoaded
        ? _formatClockTime(_report?.completedAt ?? _report?.date)
        : '8:28 am';
    final tasksTotal = _report?.tasksTotal;
    final tasksDone = _report?.tasksDone ?? 0;
    final tasksText = _hasLoaded
        ? (tasksTotal != null ? '$tasksDone of $tasksTotal done' : '—')
        : '12 of 12 done';
    final sig = _report?.signature;
    final isSigned = !_hasLoaded || (sig?.captured == true);
    final signerName = !_hasLoaded
        ? _resolveCustomerDisplayName()
        : ((sig?.name?.trim().isNotEmpty ?? false)
            ? sig!.name!.trim()
            : _resolveCustomerDisplayName());

    return _buildCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Job',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.darkNavy,
            ),
          ),
          14.verticalSpace,
          _buildKeyValueRow('Arrived', arrivedText),
          12.verticalSpace,
          _buildKeyValueRow('Finished', finishedText),
          12.verticalSpace,
          _buildKeyValueRow('Tasks', tasksText),
          12.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Customer sign-off',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textGrey,
                ),
              ),
              12.horizontalSpace,
              Flexible(
                child: isSigned
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_rounded,
                            size: 16.w,
                            color: const Color(0xFF0F7645),
                          ),
                          5.horizontalSpace,
                          Flexible(
                            child: Text(
                              signerName,
                              textAlign: TextAlign.end,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0F7645),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Text(
                        'Not signed',
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textGrey,
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemsInstalledCard(List<VisitReportInstalledItem> items) {
    final Widget body;
    if (!_hasLoaded) {
      body = Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8.w,
        runSpacing: 6.h,
        children: [
          Text(
            'Bag of salt 40lb · Skimmer lid',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w400,
              color: AppColors.textGrey,
            ),
          ),
          _buildNotBilledPill(),
        ],
      );
    } else {
      final labels = items.map((item) {
        final name = item.name!.trim();
        final qty = item.quantity;
        if (qty != null && qty > 1) {
          return '$name ×${_formatQuantity(qty)}';
        }
        return name;
      }).toList();
      final anyUnbilled = items.any((item) => item.isBilled == false);
      final allUnbilled = items.every((item) => item.isBilled == false);

      if (!anyUnbilled) {
        body = Text(
          labels.join(' · '),
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 13.5.sp,
            fontWeight: FontWeight.w400,
            color: AppColors.textGrey,
          ),
        );
      } else if (allUnbilled) {
        body = Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8.w,
          runSpacing: 6.h,
          children: [
            Text(
              labels.join(' · '),
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w400,
                color: AppColors.textGrey,
              ),
            ),
            _buildNotBilledPill(),
          ],
        );
      } else {
        final children = <Widget>[];
        for (var i = 0; i < items.length; i++) {
          final isLast = i == items.length - 1;
          children.add(
            Text(
              isLast ? labels[i] : '${labels[i]} ·',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w400,
                color: AppColors.textGrey,
              ),
            ),
          );
          if (items[i].isBilled == false) {
            children.add(_buildNotBilledPill());
          }
        }
        body = Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6.w,
          runSpacing: 6.h,
          children: children,
        );
      }
    }

    return _buildCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Items installed',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.darkNavy,
            ),
          ),
          10.verticalSpace,
          body,
        ],
      ),
    );
  }

  Widget _buildNotBilledPill() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        'Not billed',
        style: TextStyle(
          fontFamily: AppTypography.poppinsFont,
          fontSize: 11.5.sp,
          fontWeight: FontWeight.w500,
          color: AppColors.textGrey,
        ),
      ),
    );
  }

  Widget _buildNoteCard(String note, {String title = "Technician's note"}) {
    return _buildCardContainer(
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
          8.verticalSpace,
          Text(
            note,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.sp,
              fontWeight: FontWeight.w400,
              color: AppColors.textGrey,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayCustomerReportCard(
    VisitReportCustomerReport? customerReport,
  ) {
    final emails = customerReport?.emails ?? const <VisitReportEmailItem>[];
    final reportUrl = customerReport?.reportUrl;
    final pdfUrl = customerReport?.pdfUrl;

    VisitReportEmailItem? displayEmail;
    if (emails.isNotEmpty) {
      displayEmail = emails.firstWhere(
        (e) {
          final st = (e.status ?? '').trim().toLowerCase();
          return st == 'sent' || st == 'sandbox';
        },
        orElse: () => emails.first,
      );
    }

    final emailStatus = (displayEmail?.status ?? '').trim().toLowerCase();
    final isEmailSent =
        !_hasLoaded || emailStatus == 'sent' || emailStatus == 'sandbox';
    final emailTimeText =
        !_hasLoaded ? '8:29 am' : _formatClockTime(displayEmail?.createdAt);
    final recipientLabel =
        _customerFirstName(fallbackEmails: displayEmail?.to);
    final skipDetail = displayEmail?.skipReason?.trim().isNotEmpty == true
        ? displayEmail!.skipReason!.trim()
        : null;

    final showButtons = !_hasLoaded || reportUrl != null || pdfUrl != null;

    return _buildCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Customer report',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.darkNavy,
            ),
          ),
          if (!_hasLoaded || displayEmail != null) ...[
            12.verticalSpace,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    isEmailSent
                        ? 'Emailed to $recipientLabel'
                        : emailStatus == 'failed'
                            ? 'Email failed'
                            : 'Not emailed${skipDetail != null ? ' · $skipDetail' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      color: emailStatus == 'failed'
                          ? const Color(0xFFDC2626)
                          : AppColors.textGrey,
                    ),
                  ),
                ),
                10.horizontalSpace,
                if (isEmailSent)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_rounded,
                        size: 16.w,
                        color: const Color(0xFF0F7645),
                      ),
                      4.horizontalSpace,
                      Text(
                        emailTimeText != '—' ? emailTimeText : 'Sent',
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F7645),
                        ),
                      ),
                    ],
                  )
                else
                  _buildEmailStatusBadge(displayEmail?.status),
              ],
            ),
          ],
          if (showButtons) ...[
            14.verticalSpace,
            Row(
              children: [
                if (!_hasLoaded || reportUrl != null)
                  Expanded(
                    child: _buildTodayReportActionButton(
                      icon: Icons.open_in_new_rounded,
                      label: 'View report',
                      onTap: () {
                        if (reportUrl != null) {
                          _openExternalUrl(reportUrl);
                        }
                      },
                    ),
                  ),
                if ((!_hasLoaded || (reportUrl != null && pdfUrl != null)))
                  12.horizontalSpace,
                if (!_hasLoaded || pdfUrl != null)
                  Expanded(
                    child: _buildTodayReportActionButton(
                      icon: Icons.download_rounded,
                      label: 'PDF',
                      onTap: () {
                        if (pdfUrl != null) {
                          _openExternalUrl(pdfUrl);
                        }
                      },
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTodayReportActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(22.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22.r),
        child: Container(
          height: 44.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(
              color: const Color(0xFFD6E0EC),
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17.w, color: AppColors.primaryBlue),
              6.horizontalSpace,
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerReportCard(VisitReportCustomerReport customerReport) {
    final reportUrl = customerReport.reportUrl;
    final pdfUrl = customerReport.pdfUrl;
    final emails = customerReport.emails;

    return _buildCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Customer report',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.darkNavy,
            ),
          ),
          if (reportUrl != null || pdfUrl != null) ...[
            12.verticalSpace,
            Wrap(
              spacing: 10.w,
              runSpacing: 8.h,
              children: [
                if (reportUrl != null)
                  _buildReportLinkButton(
                    icon: Icons.open_in_new_rounded,
                    label: 'Online report',
                    onTap: () => _openExternalUrl(reportUrl),
                  ),
                if (pdfUrl != null)
                  _buildReportLinkButton(
                    icon: Icons.picture_as_pdf_outlined,
                    label: 'PDF report',
                    onTap: () => _openExternalUrl(pdfUrl),
                  ),
              ],
            ),
          ],
          if (emails.isNotEmpty) ...[
            14.verticalSpace,
            Text(
              'Email delivery',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.darkNavy,
              ),
            ),
            8.verticalSpace,
            ...List.generate(emails.length, (index) {
              final email = emails[index];
              final isLast = index == emails.length - 1;
              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 10.h),
                child: _buildEmailStatusRow(email),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildReportLinkButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: const Color(0xFFEBF2FD),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16.sp, color: AppColors.primaryBlue),
            6.horizontalSpace,
            Text(
              label,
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
    );
  }

  Widget _buildEmailStatusRow(VisitReportEmailItem email) {
    final title = (email.templateName?.trim().isNotEmpty ?? false)
        ? email.templateName!.trim()
        : ((email.subject?.trim().isNotEmpty ?? false)
            ? email.subject!.trim()
            : 'Service report');
    final recipients = email.to.join(', ');
    final sentAt = _formatEmailDate(email.createdAt);
    final detail = email.error?.trim().isNotEmpty == true
        ? email.error!.trim()
        : (email.skipReason?.trim().isNotEmpty == true
            ? email.skipReason!.trim()
            : null);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkNavy,
                ),
              ),
              if (recipients.isNotEmpty)
                Text(
                  recipients,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.sp,
                    color: AppColors.textGrey,
                  ),
                ),
              if (sentAt.isNotEmpty)
                Text(
                  sentAt,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 11.sp,
                    color: AppColors.textGrey,
                  ),
                ),
              if (detail != null)
                Text(
                  detail,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 11.sp,
                    color: const Color(0xFFDC2626),
                  ),
                ),
            ],
          ),
        ),
        10.horizontalSpace,
        _buildEmailStatusBadge(email.status),
      ],
    );
  }

  Widget _buildEmailStatusBadge(String? rawStatus) {
    final status = (rawStatus ?? 'unknown').trim().toLowerCase();
    Color bg;
    Color fg;
    switch (status) {
      case 'sent':
        bg = const Color(0xFFDCFCE7);
        fg = const Color(0xFF15803D);
        break;
      case 'sandbox':
        bg = const Color(0xFFE0F2FE);
        fg = const Color(0xFF0369A1);
        break;
      case 'failed':
        bg = const Color(0xFFFEE2E2);
        fg = const Color(0xFFDC2626);
        break;
      case 'skipped':
      default:
        bg = const Color(0xFFF1F5F9);
        fg = const Color(0xFF475569);
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontFamily: AppTypography.poppinsFont,
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildCardContainer({required Widget child}) {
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
      child: child,
    );
  }
}
