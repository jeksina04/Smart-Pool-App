import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_optimize_route_model.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';

/// Modal bottom sheet: "Optimise today's route"
/// Fetches recommendation via POST /api/mob/technician/routes/{id}/optimize
class OptimiseRouteBottomSheet extends StatefulWidget {
  final String? routeId;
  final void Function(
    TechnicianOptimizeRouteData data,
    TechnicianUpdateRouteOrderData? orderData,
  )? onApply;
  final VoidCallback? onKeepCurrent;

  const OptimiseRouteBottomSheet({
    super.key,
    this.routeId,
    this.onApply,
    this.onKeepCurrent,
  });

  static Future<void> show(
    BuildContext context, {
    String? routeId,
    void Function(
      TechnicianOptimizeRouteData data,
      TechnicianUpdateRouteOrderData? orderData,
    )? onApply,
    VoidCallback? onKeepCurrent,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => OptimiseRouteBottomSheet(
        routeId: routeId,
        onApply: onApply,
        onKeepCurrent: onKeepCurrent,
      ),
    );
  }

  @override
  State<OptimiseRouteBottomSheet> createState() =>
      _OptimiseRouteBottomSheetState();
}

class _OptimiseRouteBottomSheetState extends State<OptimiseRouteBottomSheet> {
  bool _isLoading = true;
  bool _isApplying = false;
  String? _errorMessage;
  String? _applyErrorMessage;
  TechnicianOptimizeRouteData? _optimizeData;

  @override
  void initState() {
    super.initState();
    _fetchOptimization();
  }

  String? _resolveRouteId() {
    if (widget.routeId != null && widget.routeId!.isNotEmpty) {
      return widget.routeId;
    }
    try {
      final routes = GetIt.I.get<StorageService>().todayRoutes?.data?.routes;
      if (routes != null && routes.isNotEmpty) {
        final todayRoute = routes.firstWhere(
          (r) => r.isToday == true,
          orElse: () => routes.first,
        );
        return todayRoute.id;
      }
    } catch (_) {}
    return null;
  }

  Future<void> _fetchOptimization() async {
    final routeId = _resolveRouteId();
    if (routeId == null || routeId.isEmpty) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Route ID not available. Pull to refresh your route.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _applyErrorMessage = null;
    });

    try {
      final res =
          await GetIt.I.get<Interactor>().optimizeTechnicianRoute(routeId);
      if (!mounted) return;
      if (res.data != null) {
        setState(() {
          _optimizeData = res.data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage =
              res.message ?? 'Unable to calculate route optimisation.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      final msg = e is HttpException
          ? e.message
          : 'Failed to optimise route. Please try again.';
      setState(() {
        _isLoading = false;
        _errorMessage = msg;
      });
    }
  }

  Future<void> _applyNewOrder() async {
    final data = _optimizeData;
    if (data == null || _isApplying) return;

    final routeId = _resolveRouteId() ?? data.routeId;
    if (routeId == null || routeId.isEmpty) {
      setState(() {
        _applyErrorMessage = 'Route ID missing.';
      });
      return;
    }

    final stopIds = (data.proposedStopIds != null &&
            data.proposedStopIds!.isNotEmpty)
        ? data.proposedStopIds!
        : (data.order
                ?.map((e) => e.stopId)
                .whereType<String>()
                .where((id) => id.isNotEmpty)
                .toList() ??
            []);

    if (stopIds.isEmpty) {
      Navigator.of(context).pop();
      widget.onApply?.call(data, null);
      return;
    }

    setState(() {
      _isApplying = true;
      _applyErrorMessage = null;
    });

    try {
      final res = await GetIt.I
          .get<Interactor>()
          .updateTechnicianRouteOrder(routeId, stopIds);
      if (!mounted) return;

      Navigator.of(context).pop();
      widget.onApply?.call(data, res.data);
    } catch (e) {
      if (!mounted) return;
      final msg = e is HttpException
          ? e.message
          : 'Failed to update route order. Please try again.';
      setState(() {
        _isApplying = false;
        _applyErrorMessage = msg;
      });
    }
  }

  String _formatMiles(num? miles) {
    if (miles == null) return '0';
    final rounded = (miles * 10).round() / 10.0;
    if (rounded == rounded.roundToDouble()) {
      return rounded.toInt().toString();
    }
    return rounded.toStringAsFixed(1);
  }

  String _formatEndsAt(String? endsAtLabel, String? endsAt) {
    if (endsAtLabel != null && endsAtLabel.isNotEmpty) {
      return endsAtLabel;
    }
    if (endsAt != null && endsAt.isNotEmpty) {
      try {
        final dt = DateTime.parse(endsAt).toLocal();
        return DateFormat('h:mm a').format(dt).toLowerCase();
      } catch (_) {}
    }
    return '—';
  }

  String _countWord(int count, {bool capitalize = false}) {
    const words = [
      'none',
      'one',
      'two',
      'three',
      'four',
      'five',
      'six',
      'seven',
      'eight',
      'nine',
      'ten',
      'eleven',
      'twelve',
    ];
    final word = (count >= 0 && count < words.length)
        ? words[count]
        : count.toString();
    if (!capitalize || word.isEmpty) return word;
    return '${word[0].toUpperCase()}${word.substring(1)}';
  }

  String _buildSubtitle(TechnicianOptimizeRouteData data) {
    final total = data.stopsTotal ?? 0;
    final done = data.stopsDone ?? 0;
    final totalStr =
        '${_countWord(total, capitalize: true)} ${total == 1 ? 'stop' : 'stops'}';
    final doneStr = done == 0
        ? 'none already done'
        : '${_countWord(done)} already done';

    if (data.changed == false) {
      return '$totalStr, $doneStr. The current order is already best.';
    }
    return '$totalStr, $doneStr. Here is what we would change.';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top drag handle
              Center(
                child: Container(
                  width: 36.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD6DFE8),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              14.verticalSpace,

              // Header Row: Title & Close Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      'Optimise today’s route',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkNavy,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(16.r),
                    child: Container(
                      width: 32.w,
                      height: 32.w,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFEDF2F7),
                          width: 1,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x06102A50),
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          Icons.close_rounded,
                          size: 18.w,
                          color: AppColors.darkNavy,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              6.verticalSpace,

              if (_isLoading) ...[
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 48.h),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(
                          color: AppColors.primaryBlue,
                        ),
                        14.verticalSpace,
                        Text(
                          'Calculating optimal route...',
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else if (_errorMessage != null || _optimizeData == null) ...[
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 28.h),
                  child: Column(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 38.w,
                        color: const Color(0xFFC5221F),
                      ),
                      10.verticalSpace,
                      Text(
                        _errorMessage ?? 'Unable to load route optimisation.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 13.5.sp,
                          color: AppColors.textGrey,
                          height: 1.4,
                        ),
                      ),
                      18.verticalSpace,
                      SizedBox(
                        width: double.infinity,
                        height: 48.h,
                        child: ElevatedButton(
                          onPressed: _fetchOptimization,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryBlue,
                            foregroundColor: AppColors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24.r),
                            ),
                          ),
                          child: Text(
                            'Try again',
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 14.5.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                _buildLoadedContent(_optimizeData!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadedContent(TechnicianOptimizeRouteData data) {
    final savedMiles = data.saved?.miles ?? 0;
    final savedMinutes = data.saved?.minutes ?? 0;
    final reasons = data.reasons ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Subtitle
        Text(
          _buildSubtitle(data),
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 13.sp,
            fontWeight: FontWeight.w400,
            color: AppColors.textGrey,
            height: 1.4,
          ),
        ),
        18.verticalSpace,

        // Comparison cards: Now vs Optimised
        _buildComparisonCardsRow(data),
        12.verticalSpace,

        // Green saved pill chip: "✓ X mi · Y min saved"
        _buildSavedChip(savedMiles, savedMinutes),
        20.verticalSpace,

        // Section: Why this order (hidden when empty)
        if (reasons.isNotEmpty) ...[
          Text(
            'Why this order',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 17.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.darkNavy,
            ),
          ),
          12.verticalSpace,
          _buildReasonsCard(reasons),
          16.verticalSpace,
        ],

        // Amber Recommendation Banner (note)
        _buildRecommendationBanner(data.note),
        20.verticalSpace,

        if (_applyErrorMessage != null) ...[
          Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Text(
              _applyErrorMessage!,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFFC5221F),
              ),
            ),
          ),
        ],

        // "Apply new order" Primary Blue Button
        SizedBox(
          width: double.infinity,
          height: 52.h,
          child: ElevatedButton(
            onPressed: _isApplying ? null : _applyNewOrder,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              disabledBackgroundColor: AppColors.primaryBlue.withOpacity(0.7),
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26.r),
              ),
            ),
            child: _isApplying
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 18.w,
                        height: 18.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      ),
                      10.horizontalSpace,
                      Text(
                        'Applying...',
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 15.5.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  )
                : Text(
                    'Apply new order',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 15.5.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
          ),
        ),
        12.verticalSpace,

        // "Keep current order" White Pill Button
        Container(
          width: double.infinity,
          height: 52.h,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(26.r),
            border: Border.all(color: const Color(0xFFEDF2F7), width: 1),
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
              onTap: _isApplying
                  ? null
                  : () {
                      Navigator.of(context).pop();
                      widget.onKeepCurrent?.call();
                    },
              borderRadius: BorderRadius.circular(26.r),
              child: Center(
                child: Text(
                  'Keep current order',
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
      ],
    );
  }

  Widget _buildSavedChip(num savedMiles, int savedMinutes) {
    return Center(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F6EE),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_rounded,
              size: 14.w,
              color: const Color(0xFF0F7645),
            ),
            6.horizontalSpace,
            Text(
              '${_formatMiles(savedMiles)} mi · $savedMinutes min saved',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F7645),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonCardsRow(TechnicianOptimizeRouteData data) {
    final nowMiles = _formatMiles(data.nowMetrics?.miles);
    final nowEnds = _formatEndsAt(
      data.nowMetrics?.endsAtLabel,
      data.nowMetrics?.endsAt,
    );

    final optMiles = _formatMiles(data.optimised?.miles);
    final optEnds = _formatEndsAt(
      data.optimised?.endsAtLabel,
      data.optimised?.endsAt,
    );

    return Row(
      children: [
        // "Now" Card
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: const Color(0xFFEDF2F7), width: 1),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x06102A50),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  'Now',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textGrey,
                  ),
                ),
                4.verticalSpace,
                Text(
                  '$nowMiles mi',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkNavy,
                    height: 1.15,
                  ),
                ),
                4.verticalSpace,
                Text(
                  'ends $nowEnds',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 11.sp,
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ),
        ),
        14.horizontalSpace,

        // "Optimised" Card (Mint green background)
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F6EE),
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Column(
              children: [
                Text(
                  'Optimised',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F7645),
                  ),
                ),
                4.verticalSpace,
                Text(
                  '$optMiles mi',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F7645),
                    height: 1.15,
                  ),
                ),
                4.verticalSpace,
                Text(
                  'ends $optEnds',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 11.sp,
                    color: const Color(0xFF0F7645),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReasonsCard(List<OptimizeReasonItem> reasons) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFEDF2F7), width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06102A50),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: List.generate(reasons.length, (index) {
          final reason = reasons[index];
          final visual = _reasonVisualForKind(reason.kind);
          return Column(
            children: [
              _buildReasonRow(
                icon: visual.icon,
                iconBg: visual.iconBg,
                title: reason.title ?? '',
                description: reason.detail ?? '',
              ),
              if (index != reasons.length - 1)
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFF0F3F6),
                ),
            ],
          );
        }),
      ),
    );
  }

  _ReasonVisual _reasonVisualForKind(String? kind) {
    final k = kind?.toLowerCase() ?? '';
    if (k.contains('water') || k.contains('chlorine') || k.contains('safety')) {
      return _ReasonVisual(
        icon: Icon(
          Icons.water_drop_outlined,
          size: 19.w,
          color: const Color(0xFFC5221F),
        ),
        iconBg: const Color(0xFFFDF0F0),
      );
    }
    if (k.contains('part') ||
        k.contains('equip') ||
        k.contains('pair') ||
        k.contains('repair') ||
        k.contains('truck')) {
      return _ReasonVisual(
        icon: SvgPicture.asset(
          AppAssets.icWrench,
          width: 18.w,
          height: 18.w,
          colorFilter: const ColorFilter.mode(
            AppColors.primaryBlue,
            BlendMode.srcIn,
          ),
        ),
        iconBg: const Color(0xFFEDF4FE),
      );
    }
    return _ReasonVisual(
      icon: SvgPicture.asset(
        AppAssets.icRoute,
        width: 18.w,
        height: 18.w,
        colorFilter: const ColorFilter.mode(
          Color(0xFF0F7645),
          BlendMode.srcIn,
        ),
      ),
      iconBg: const Color(0xFFE2F6EC),
    );
  }

  Widget _buildReasonRow({
    required Widget icon,
    required Color iconBg,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Center(child: icon),
          ),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
                3.verticalSpace,
                Text(
                  description,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textGrey,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationBanner(String? note) {
    final text = (note != null && note.isNotEmpty)
        ? note
        : 'A recommendation, not an instruction. Keep your own order if you prefer, or re-optimise on the road.';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF3DD),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFF6E2BA), width: 1),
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
                Color(0xFFB57008),
                BlendMode.srcIn,
              ),
            ),
          ),
          8.horizontalSpace,
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF7A4D05),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReasonVisual {
  final Widget icon;
  final Color iconBg;

  const _ReasonVisual({
    required this.icon,
    required this.iconBg,
  });
}
