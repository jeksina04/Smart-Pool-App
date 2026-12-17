import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_visit_dosage_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_detail_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_tools_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';

/// Screen: "T10 · AI recommendation (dosage)"
/// Calls POST /api/mob/technician/visits/{id}/dosage on open with typed readings.
/// Keeps "Actually added" amounts in memory for Complete (T19) without extra calls.
class TechAiRecommendationScreen extends StatefulWidget {
  final String? visitId;
  final String? etag;
  final String? customerName;
  final TechnicianVisitDetailData? visitData;
  final List<Map<String, dynamic>>? readings;
  final num? waterTempF;

  const TechAiRecommendationScreen({
    super.key,
    this.visitId,
    this.etag,
    this.customerName,
    this.visitData,
    this.readings,
    this.waterTempF,
  });

  @override
  State<TechAiRecommendationScreen> createState() =>
      _TechAiRecommendationScreenState();
}

class _TechAiRecommendationScreenState
    extends State<TechAiRecommendationScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _actuallyAddedKey = GlobalKey();

  String? _visitId;
  bool _isLoading = false;
  String? _errorMessage;
  TechnicianDosageData? _dosageData;
  final List<_AddedChemicalEntry> _addedEntries = <_AddedChemicalEntry>[];
  String? _pendingIdempotencyKey;

  @override
  void initState() {
    super.initState();
    _visitId = _resolveVisitId();
    _fetchDosageRecommendation();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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

  List<Map<String, dynamic>> _resolveReadingsPayload() {
    if (widget.readings != null && widget.readings!.isNotEmpty) {
      return widget.readings!;
    }
    final id = _visitId;
    if (id != null && id.isNotEmpty) {
      final session = GetIt.I.get<StorageService>().getVisitSession(id);
      if (session != null && session.readingValues.isNotEmpty) {
        return session.toReadingsPayload();
      }
    }
    final fromDetail = widget.visitData?.readings ?? const <VisitReadingModel>[];
    return fromDetail
        .where((r) => r.code != null && r.value != null)
        .map(
          (r) => <String, dynamic>{
            'parameterCode': r.code,
            'value': r.value,
          },
        )
        .toList();
  }

  TechnicianRoutesRepo _createRepo() =>
      TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl());

  Future<void> _fetchDosageRecommendation() async {
    final id = _visitId;
    if (id == null || id.isEmpty) {
      setState(() {
        _errorMessage = 'Visit ID missing — unable to load dosage guidance.';
      });
      return;
    }

    _pendingIdempotencyKey ??= ApiService.generateUuidV4();
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final readingsPayload = _resolveReadingsPayload();
      final res = GetIt.I.isRegistered<GetTechnicianDosageRecommendation>()
          ? await GetIt.I.get<GetTechnicianDosageRecommendation>()(
              visitId: id,
              readings: readingsPayload,
              waterTempF: widget.waterTempF,
              idempotencyKey: _pendingIdempotencyKey,
            )
          : await _createRepo().getDosageRecommendation(
              visitId: id,
              readings: readingsPayload,
              waterTempF: widget.waterTempF,
              idempotencyKey: _pendingIdempotencyKey,
            );
      if (!mounted) return;

      _pendingIdempotencyKey = null;
      final data = res.data;
      _addedEntries.clear();
      for (final rec in data?.recommendations ?? const <TechnicianDosageRecommendation>[]) {
        final unit = rec.unit?.trim() ?? '';
        _addedEntries.add(
          _AddedChemicalEntry(
            recommendation: rec,
            amount: (rec.dose ?? 0).toDouble(),
            step: _isCountUnit(unit) ? 1.0 : 0.5,
          ),
        );
      }

      setState(() {
        _dosageData = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e is HttpException
            ? e.message
            : 'Unable to calculate dosage recommendation.';
      });
    }
  }

  bool _isCountUnit(String unit) {
    final lower = unit.toLowerCase();
    return lower.contains('tab') ||
        lower.contains('bag') ||
        lower.contains('count') ||
        lower == 'ea' ||
        lower == 'pcs';
  }

  String _formatAmount(double value, String unit) {
    if (_isCountUnit(unit) || (value - value.roundToDouble()).abs() < 0.0001) {
      return value.round().toString();
    }
    return double.parse(value.toStringAsFixed(2)).toString();
  }

  String _formatDoseWithUnit(num? dose, String? unit) {
    if (dose == null) return '—';
    final u = unit?.trim() ?? '';
    final formatted = _formatAmount(dose.toDouble(), u);
    return u.isEmpty ? formatted : '$formatted $u';
  }

  Future<void> _onOverridePressed() async {
    final ctx = _actuallyAddedKey.currentContext;
    if (ctx != null) {
      await Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    }
    if (!mounted || _addedEntries.isEmpty) return;
    await _editAddedEntry(_addedEntries.first);
  }

  Future<void> _editAddedEntry(_AddedChemicalEntry entry) async {
    final unit = entry.recommendation.unit?.trim() ?? '';
    final controller = TextEditingController(
      text: _formatAmount(entry.amount, unit),
    );
    final updated = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(entry.recommendation.chemicalName ?? 'Chemical amount'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: unit.isNotEmpty ? 'Amount ($unit)' : 'Amount',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final parsed = double.tryParse(controller.text.trim());
              if (parsed != null && parsed >= 0) {
                Navigator.of(dialogContext).pop(parsed);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (mounted && updated != null) {
      setState(() {
        entry.amount = updated;
      });
    }
  }

  void _onConfirmPressed() {
    final id = _visitId;
    if (id != null && id.isNotEmpty) {
      final session = GetIt.I.get<StorageService>().getOrCreateVisitSession(id);
      session.chemicalsUsed = _addedEntries
          .where((e) => e.amount > 0)
          .map(
            (e) => <String, dynamic>{
              if (e.recommendation.parameterCode != null)
                'parameterCode': e.recommendation.parameterCode,
              if (e.recommendation.chemicalName != null)
                'chemicalName': e.recommendation.chemicalName,
              'dose': e.amount,
              if (e.recommendation.unit != null)
                'unit': e.recommendation.unit,
            },
          )
          .toList();
    }
    Navigator.of(context).pushNamed(
      Routes.techPhotosVideo,
      arguments: <String, dynamic>{
        'visitId': _visitId,
        'visitData': widget.visitData,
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
            _buildHeaderBar(),
            Expanded(
              child: _isLoading
                  ? const FullScreenLoader()
                  : _errorMessage != null && _dosageData == null
                      ? _buildErrorState()
                      : _buildContent(),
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
              _errorMessage ?? 'Unable to load dosage recommendation.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 14.sp,
                color: const Color(0xFF64748B),
              ),
            ),
            16.verticalSpace,
            ElevatedButton(
              onPressed: _fetchDosageRecommendation,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final recommendations =
        _dosageData?.recommendations ?? const <TechnicianDosageRecommendation>[];
    final firstRec = recommendations.isNotEmpty ? recommendations.first : null;
    final furtherRecs = recommendations.length > 1
        ? recommendations.skip(1).toList()
        : const <TechnicianDosageRecommendation>[];
    final nothingToAddMsg = _dosageData?.message?.trim();

    return SingleChildScrollView(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRecommendedDoseCard(
            firstRec: firstRec,
            nothingToAddMsg: nothingToAddMsg,
          ),
          16.verticalSpace,
          if (furtherRecs.isNotEmpty) ...[
            _buildChemicalsListCard(furtherRecs),
            14.verticalSpace,
          ],
          _buildUnitsInfoBanner(),
          12.verticalSpace,
          _buildAdvisoryBanner(),
          if (_addedEntries.isNotEmpty) ...[
            20.verticalSpace,
            Container(
              key: _actuallyAddedKey,
              child: Text(
                'Actually added',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 17.5.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkNavy,
                ),
              ),
            ),
            12.verticalSpace,
            ..._addedEntries.map(
              (entry) => Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: _buildActuallyAddedCard(entry),
              ),
            ),
          ],
          16.verticalSpace,
          _buildBottomButtonsRow(),
          24.verticalSpace,
        ],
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
            'AI recommendation',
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

  Widget _buildRecommendedDoseCard({
    required TechnicianDosageRecommendation? firstRec,
    required String? nothingToAddMsg,
  }) {
    final volume = _dosageData?.volumeGallons;
    final source = _dosageData?.source?.trim().toLowerCase() ?? 'rules';
    final hideConfidencePill = source == 'rules' || source.isEmpty;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recommended dose',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 14.5.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF7D8A99),
                ),
              ),
              if (!hideConfidencePill)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF4FF),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    source,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                )
              else if (volume != null)
                Text(
                  '${volume.round()} gal pool',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF7D8A99),
                  ),
                ),
            ],
          ),
          8.verticalSpace,
          if (firstRec == null) ...[
            Text(
              (nothingToAddMsg != null && nothingToAddMsg.isNotEmpty)
                  ? nothingToAddMsg
                  : 'Nothing to add — water readings are balanced.',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 17.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.darkNavy,
              ),
            ),
          ] else ...[
            Text(
              _formatDoseWithUnit(firstRec.dose, firstRec.unit),
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 32.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.darkNavy,
              ),
            ),
            6.verticalSpace,
            Text(
              firstRec.chemicalName ?? '',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.darkNavy,
              ),
            ),
            if (firstRec.explanation != null &&
                firstRec.explanation!.trim().isNotEmpty) ...[
              6.verticalSpace,
              Text(
                firstRec.explanation!.trim(),
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 12.5.sp,
                  color: const Color(0xFF7D8A99),
                  height: 1.4,
                ),
              ),
            ],
            if (firstRec.instructions != null &&
                firstRec.instructions!.trim().isNotEmpty) ...[
              12.verticalSpace,
              Text(
                'How to add it',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkNavy,
                ),
              ),
              4.verticalSpace,
              Text(
                firstRec.instructions!.trim(),
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 12.5.sp,
                  color: const Color(0xFF475569),
                  height: 1.4,
                ),
              ),
            ],
            if (firstRec.warning != null &&
                firstRec.warning!.trim().isNotEmpty) ...[
              10.verticalSpace,
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF2F2),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: const Color(0xFFFFDEDE)),
                ),
                child: Text(
                  firstRec.warning!.trim(),
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFB71C1C),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildChemicalsListCard(
    List<TechnicianDosageRecommendation> recs,
  ) {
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
          for (int i = 0; i < recs.length; i++) ...[
            _buildChemicalRow(recs[i]),
            if (i < recs.length - 1) _buildDivider(),
          ],
        ],
      ),
    );
  }

  Widget _buildChemicalRow(TechnicianDosageRecommendation rec) {
    final unit = rec.unit?.trim() ?? '';
    final isCount = _isCountUnit(unit);
    final subtitle = rec.reading != null
        ? 'Reading: ${rec.reading}${rec.target != null ? ' → ${rec.target}' : ''}'
        : (isCount ? 'count' : 'dosage');

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F6FF),
              borderRadius: BorderRadius.circular(11.r),
            ),
            child: Center(
              child: SvgPicture.asset(
                isCount ? AppAssets.icShoppingBag : AppAssets.icDrop,
                width: 18.w,
                height: 18.w,
                colorFilter: const ColorFilter.mode(
                  AppColors.primaryBlue,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rec.chemicalName ?? rec.parameterCode ?? 'Chemical',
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
          Text(
            _formatDoseWithUnit(rec.dose, rec.unit),
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 15.5.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryBlue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Divider(
        height: 1.h,
        thickness: 1.h,
        color: const Color(0xFFEFF3F8),
      ),
    );
  }

  Widget _buildUnitsInfoBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF4FF),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: SvgPicture.asset(
              AppAssets.icAiRecommendation,
              width: 15.w,
              height: 15.w,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryBlue,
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
                  fontSize: 12.sp,
                  color: AppColors.primaryBlue,
                  height: 1.45,
                ),
                children: const [
                  TextSpan(
                    text: 'US units (lb / gal / oz). ',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  TextSpan(
                    text:
                        'Tablets and bags are counted, never converted. The unit system is a company setting — switching it re-labels weights and volumes and leaves counts alone.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdvisoryBanner() {
    final apiAdvisory = _dosageData?.advisory?.trim();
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
            child: apiAdvisory != null && apiAdvisory.isNotEmpty
                ? Text(
                    apiAdvisory,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 12.sp,
                      color: const Color(0xFF7A4D05),
                      height: 1.45,
                    ),
                  )
                : RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 12.sp,
                        color: const Color(0xFF7A4D05),
                        height: 1.45,
                      ),
                      children: const [
                        TextSpan(
                          text: 'Advisory only. ',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        TextSpan(
                          text:
                              'You are responsible for what you add. Verify against the label before dosing.',
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildActuallyAddedCard(_AddedChemicalEntry entry) {
    final unit = entry.recommendation.unit?.trim() ?? '';
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              entry.recommendation.chemicalName ??
                  entry.recommendation.parameterCode ??
                  'Chemical',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.darkNavy,
              ),
            ),
          ),
          8.horizontalSpace,
          Row(
            children: [
              InkWell(
                onTap: () {
                  setState(() {
                    entry.amount =
                        (entry.amount - entry.step).clamp(0.0, 99999.0);
                  });
                },
                borderRadius: BorderRadius.circular(18.r),
                child: Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7FAFC),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.remove_rounded,
                      size: 18.w,
                      color: AppColors.darkNavy,
                    ),
                  ),
                ),
              ),
              10.horizontalSpace,
              InkWell(
                onTap: () => _editAddedEntry(entry),
                borderRadius: BorderRadius.circular(8.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                  child: Text(
                    _formatDoseWithUnit(entry.amount, unit),
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 15.5.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkNavy,
                    ),
                  ),
                ),
              ),
              10.horizontalSpace,
              InkWell(
                onTap: () {
                  setState(() {
                    entry.amount += entry.step;
                  });
                },
                borderRadius: BorderRadius.circular(18.r),
                child: Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7FAFC),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.add_rounded,
                      size: 18.w,
                      color: AppColors.darkNavy,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButtonsRow() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 52.h,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(26.r),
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
                onTap: _onOverridePressed,
                borderRadius: BorderRadius.circular(26.r),
                child: Center(
                  child: Text(
                    'Override',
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
        Expanded(
          child: SizedBox(
            height: 52.h,
            child: ElevatedButton(
              onPressed: _onConfirmPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26.r),
                ),
              ),
              child: Text(
                'Confirm',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 15.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AddedChemicalEntry {
  final TechnicianDosageRecommendation recommendation;
  double amount;
  final double step;

  _AddedChemicalEntry({
    required this.recommendation,
    required this.amount,
    required this.step,
  });
}
