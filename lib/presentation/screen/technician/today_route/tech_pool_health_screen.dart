import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_pool_health_interactor.dart';
import 'package:flutter_skeleton/domain/interactor/technician_visit_detail_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_pool_health_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';

/// Screen: "T13 · Stop detail — Pool health"
/// Loads read-only pool health via GET /api/mob/technician/pools/{id}/health.
/// Displays score ring (or "No water test yet" when score is null), status color,
/// component metrics, risk pill, "Why this score" summary, and read-only note.
class TechPoolHealthScreen extends StatefulWidget {
  final String? poolId;
  final String? visitId;
  final String? customerName;
  final int? overallScore;
  final int? equipmentScore;
  final int? chemistryScore;
  final int? cleanlinessScore;
  final String? riskLevel;
  final String? whyThisScore;

  const TechPoolHealthScreen({
    super.key,
    this.poolId,
    this.visitId,
    this.customerName,
    this.overallScore = 92,
    this.equipmentScore = 96,
    this.chemistryScore = 100,
    this.cleanlinessScore = 88,
    this.riskLevel = 'Low',
    this.whyThisScore =
        'Chemistry has been in range for 6 straight visits. Cleanliness dropped after heavy leaf fall on 21 Jul. Salt cell is 14 months old — watch for output drop.',
  });

  @override
  State<TechPoolHealthScreen> createState() => _TechPoolHealthScreenState();
}

class _TechPoolHealthScreenState extends State<TechPoolHealthScreen> {
  String? _resolvedPoolId;
  TechnicianPoolHealthData? _healthData;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _resolvedPoolId = _findPoolId();
    if (_resolvedPoolId != null && _resolvedPoolId!.isNotEmpty) {
      _fetchPoolHealth();
    } else if (widget.visitId != null && widget.visitId!.trim().isNotEmpty) {
      _resolvePoolFromVisitAndFetch();
    }
  }

  String? _findPoolId() {
    final direct = widget.poolId?.trim();
    if (direct != null && direct.isNotEmpty) return direct;

    final visit = widget.visitId?.trim();
    final name = widget.customerName?.trim();
    try {
      return GetIt.I
          .get<StorageService>()
          .todayRoutes
          ?.data
          ?.resolveLinkIds(
            visitId: visit,
            customerName: name,
          )
          .poolId;
    } catch (_) {}
    return null;
  }

  bool get _hasPoolId =>
      (_resolvedPoolId != null && _resolvedPoolId!.trim().isNotEmpty) ||
      (widget.visitId != null && widget.visitId!.trim().isNotEmpty);

  TechnicianRoutesRepo _createRepo() =>
      TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl());

  Future<void> _resolvePoolFromVisitAndFetch() async {
    final visitId = widget.visitId?.trim();
    if (visitId == null || visitId.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final visitRes = GetIt.I.isRegistered<GetTechnicianVisitDetail>()
          ? await GetIt.I.get<GetTechnicianVisitDetail>()(visitId)
          : await _createRepo().getVisitDetail(visitId);
      final foundPoolId =
          (visitRes.data?.pool?.id ?? visitRes.data?.poolId)?.trim();
      if (!mounted) return;
      if (foundPoolId != null && foundPoolId.isNotEmpty) {
        _resolvedPoolId = foundPoolId;
        await _fetchPoolHealth();
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Pool ID unavailable for this stop.';
        });
      }
    } catch (e) {
      debugPrint('TechPoolHealthScreen resolve visit error: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage =
            e is HttpException ? e.message : 'Unable to load pool health.';
      });
    }
  }

  Future<void> _fetchPoolHealth() async {
    final id = (_resolvedPoolId ?? _findPoolId())?.trim();
    if (id == null || id.isEmpty) {
      if (widget.visitId != null && widget.visitId!.trim().isNotEmpty) {
        await _resolvePoolFromVisitAndFetch();
      } else if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Pool ID unavailable for this stop.';
        });
      }
      return;
    }
    _resolvedPoolId = id;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = GetIt.I.isRegistered<GetTechnicianPoolHealth>()
          ? await GetIt.I.get<GetTechnicianPoolHealth>()(id)
          : await _createRepo().getPoolHealth(id);
      if (!mounted) return;
      setState(() {
        _healthData = res.data;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('TechPoolHealthScreen fetchPoolHealth error: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage =
            e is HttpException ? e.message : 'Unable to load pool health.';
      });
    }
  }

  int? get _score =>
      _healthData != null ? _healthData!.score : widget.overallScore;

  String? get _statusLabel => _healthData?.status;

  String _componentText(int? apiValue, int? fallbackValue) {
    if (_healthData != null) {
      return apiValue != null ? '$apiValue' : '—';
    }
    return fallbackValue != null ? '$fallbackValue' : '—';
  }

  String? get _riskRaw =>
      _healthData != null ? _healthData!.risk : widget.riskLevel;

  String get _whyText {
    if (_healthData != null) {
      final sentences = (_healthData!.why ?? const <String>[])
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      if (sentences.isNotEmpty) {
        return sentences.join(' ');
      }
      return _score == null
          ? 'No water test readings recorded yet.'
          : 'No score explanation recorded yet.';
    }
    final fallback = widget.whyThisScore?.trim() ?? '';
    return fallback.isNotEmpty ? fallback : '—';
  }

  ({Color ring, Color track}) _resolveRingColors(int score) {
    final s = (_statusLabel ?? '').trim().toLowerCase();
    if (s == 'good') {
      return (ring: const Color(0xFF13A05D), track: const Color(0xFFE2F6EC));
    }
    if (s == 'fair') {
      return (ring: const Color(0xFFF59E0B), track: const Color(0xFFFEF3E2));
    }
    if (s == 'poor') {
      return (ring: const Color(0xFFD32F2F), track: const Color(0xFFFDECEC));
    }
    if (score >= 80) {
      return (ring: const Color(0xFF13A05D), track: const Color(0xFFE2F6EC));
    }
    if (score >= 60) {
      return (ring: const Color(0xFFF59E0B), track: const Color(0xFFFEF3E2));
    }
    return (ring: const Color(0xFFD32F2F), track: const Color(0xFFFDECEC));
  }

  ({String? label, Color bg, Color text}) _resolveRiskStyle(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) {
      return (
        label: null,
        bg: const Color(0xFFF0F3F7),
        text: const Color(0xFF7D8A99),
      );
    }
    switch (trimmed.toLowerCase()) {
      case 'low':
        return (
          label: 'Low',
          bg: const Color(0xFFEAF8F0),
          text: const Color(0xFF13A05D),
        );
      case 'medium':
        return (
          label: 'Medium',
          bg: const Color(0xFFFEF3E2),
          text: const Color(0xFFB57008),
        );
      case 'high':
        return (
          label: 'High',
          bg: const Color(0xFFFDECEC),
          text: const Color(0xFFC5221F),
        );
      default:
        final cap = '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
        return (
          label: cap,
          bg: const Color(0xFFEAF8F0),
          text: const Color(0xFF13A05D),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _healthData == null) {
      return const FullScreenLoader();
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Header bar with circular back button and static "Pool health" title
            _buildHeaderBar(context),

            Expanded(
              child: RefreshIndicator(
                onRefresh: _hasPoolId ? _fetchPoolHealth : () async {},
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                  child: Column(
                    children: [
                      if (_errorMessage != null && _healthData == null)
                        _buildErrorBanner(_errorMessage!),

                      10.verticalSpace,

                      // Circular Score Gauge (or "No water test yet" empty state when score == null)
                      _buildScoreSection(),
                      24.verticalSpace,

                      // Metrics Breakdown Card (Equipment, Chemistry, Cleanliness, Risk)
                      _buildMetricsCard(),
                      16.verticalSpace,

                      // "Why this score" Card
                      _buildWhyThisScoreCard(),
                      16.verticalSpace,

                      // Static read-only technician disclaimer
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          child: Text(
                            'Read-only for the technician role.',
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF7D8A99),
                            ),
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
            onPressed: _fetchPoolHealth,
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
          Text(
            'Pool health',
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

  Widget _buildScoreSection() {
    final score = _score;
    if (score == null) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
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
            Container(
              width: 56.w,
              height: 56.w,
              decoration: const BoxDecoration(
                color: Color(0xFFEDF4FE),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  Icons.science_outlined,
                  size: 26.w,
                  color: AppColors.primaryBlue,
                ),
              ),
            ),
            12.verticalSpace,
            Text(
              'No water test yet',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 17.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.darkNavy,
              ),
            ),
            4.verticalSpace,
            Text(
              'Pool health score will appear after the first water test.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.5.sp,
                color: const Color(0xFF7D8A99),
              ),
            ),
          ],
        ),
      );
    }

    final colors = _resolveRingColors(score);

    return Center(
      child: SizedBox(
        width: 140.w,
        height: 140.w,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 136.w,
              height: 136.w,
              child: CircularProgressIndicator(
                value: score.clamp(0, 100) / 100.0,
                strokeWidth: 10.w,
                backgroundColor: colors.track,
                valueColor: AlwaysStoppedAnimation<Color>(colors.ring),
                strokeCap: StrokeCap.round,
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$score',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 34.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkNavy,
                    height: 1.1,
                  ),
                ),
                2.verticalSpace,
                Text(
                  'out of 100',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF7D8A99),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsCard() {
    final equipmentText = _componentText(
      _healthData?.components?.equipment,
      widget.equipmentScore,
    );
    final chemistryText = _componentText(
      _healthData?.components?.chemistry,
      widget.chemistryScore,
    );
    final cleanlinessText = _componentText(
      _healthData?.components?.cleanliness,
      widget.cleanlinessScore,
    );
    final riskStyle = _resolveRiskStyle(_riskRaw);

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
        children: [
          _buildMetricRow(
            label: 'Equipment',
            trailing: _buildScoreValueText(equipmentText),
          ),
          _buildMetricDivider(),
          _buildMetricRow(
            label: 'Chemistry',
            trailing: _buildScoreValueText(chemistryText),
          ),
          _buildMetricDivider(),
          _buildMetricRow(
            label: 'Cleanliness',
            trailing: _buildScoreValueText(cleanlinessText),
          ),
          _buildMetricDivider(),
          _buildMetricRow(
            label: 'Risk',
            trailing: riskStyle.label != null
                ? Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: riskStyle.bg,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      riskStyle.label!,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
                        color: riskStyle.text,
                      ),
                    ),
                  )
                : _buildScoreValueText('—'),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: const Divider(height: 1, color: Color(0xFFF0F3F7)),
    );
  }

  Widget _buildScoreValueText(String text) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: AppTypography.poppinsFont,
        fontSize: 14.5.sp,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF5D6B7C),
      ),
    );
  }

  Widget _buildMetricRow({
    required String label,
    required Widget trailing,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.darkNavy,
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _buildWhyThisScoreCard() {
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
            'Why this score',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 15.5.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.darkNavy,
            ),
          ),
          10.verticalSpace,
          Text(
            _whyText,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.sp,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF5D6B7C),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
