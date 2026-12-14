import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../domain/model/customer_model/customer_home_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/water_metric_formatter.dart';
import 'metric_tile.dart';
import 'water_quality_card.dart';

class WaterMetricsSection extends StatelessWidget {
  final bool isNewUser;
  final String waterQualityStatus;
  final String? completedAt;
  final List<ReadingModel> readings;
  final Map<String, WaterTrendModel>? waterTrends;

  const WaterMetricsSection({
    super.key,
    required this.isNewUser,
    required this.waterQualityStatus,
    this.completedAt,
    required this.readings,
    this.waterTrends,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = WaterMetricFormatter(readings: readings, trends: waterTrends);
    final phReading = formatter.getReading('ph');
    final chlorineReading = formatter.getReading('free_chlorine');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: WaterQualityCard(
            isNewUser: isNewUser,
            statusText: waterQualityStatus,
            completedAt: completedAt,
          ),
        ),
        8.horizontalSpace,
        Expanded(
          flex: 5,
          child: Column(
            children: [
              MetricTile(
                isNewUser: isNewUser,
                titleKey: 'ph_level',
                reading: phReading,
                points: formatter.getTrendPoints('ph'),
                lineColor: AppColors.profileActive,
                formatter: formatter,
              ),
              16.verticalSpace,
              MetricTile(
                isNewUser: isNewUser,
                titleKey: 'chlorine_level',
                reading: chlorineReading,
                unit: chlorineReading?.unit,
                points: formatter.getTrendPoints('free_chlorine'),
                lineColor: AppColors.chlorineChartColor,
                formatter: formatter,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/*import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../../../../domain/model/customer_model/customer_home_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import '../../../../service/navigation.dart';
import '../../water_test/widgets/reading_chart_card.dart';

class WaterMetricsSection extends StatelessWidget {
  final bool isNewUser;
  final String waterQualityStatus;
  final String? completedAt;
  final List<ReadingModel> readings;
  final Map<String, WaterTrendModel>? waterTrends;

  const WaterMetricsSection({
    super.key,
    required this.isNewUser,
    required this.waterQualityStatus,
    this.completedAt,
    required this.readings,
    this.waterTrends
  });

  ReadingModel? _getReading(String code) {
    try {
      return readings.firstWhere((r) => r.parameterCode == code);
    } catch (_) {
      return null;
    }
  }

  List<double> _getTrendPoints(String code) {
    if (waterTrends == null) return [];

    WaterTrendModel? trend = waterTrends![code];
    if (trend == null && code == 'free_chlorine') {
      trend = waterTrends!['chlorine'];
    }

    if (trend?.points == null || trend!.points!.isEmpty) return [];

    return trend.points!
        .where((p) => p.value != null)
        .map((p) => (p.value!).toDouble())
        .toList();
  }

  String _getStatusLabel(ReadingModel? reading) {
    if (reading == null || reading.value == null) {
      return 'Awaiting';
    }

    if (reading.isOutOfRange != true) {
      return 'Normal';
    }

    final val = reading.value!;
    final min = reading.minNormal;
    final max = reading.maxNormal;

    if (min != null && val < min) return 'Low';
    if (max != null && val > max) return 'High';

    return 'Needs Attention';
  }

  @override
  Widget build(BuildContext context) {
    final phReading = _getReading('ph');
    final chlorineReading = _getReading('free_chlorine');
    final phPoints = _getTrendPoints('ph');
    final chlorinePoints = _getTrendPoints('free_chlorine');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: _waterCard(context),
        ),

        8.horizontalSpace,

        /// pH and Chlorine Metrics
        Expanded(
          flex: 5,
          child: Column(
            children: [
              // Dynamic pH Metric
              _buildMetric(
                context,
                'ph_level',
                phReading,
                points: phPoints,
                lineColor: AppColors.profileActive,
              ),


              16.verticalSpace,

              // Dynamic Chlorine Metric
              _buildMetric(
                context,
                'chlorine_level',
                chlorineReading,
                unit: chlorineReading?.unit,
                points: chlorinePoints,
                lineColor: AppColors.chlorineChartColor,
              ),],
          ),
        ),
      ],
    );
  }

  /// Water Quality Card
  Widget _waterCard(BuildContext context) => GestureDetector(
    onTap: isNewUser ? null : () => Navigator.pushNamed(context, Routes.poolHealth,),
    child: Container(
      height: 232.h,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isNewUser
              ? AppColors.newUserWaterQualityGradient
              : AppColors.waterQualityGradient,
        ),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.getString('water_quality'),
            style: AppTypography.waterQualityLabel,
          ),

          4.verticalSpace,
          Text(
            isNewUser
                ? context.getString('no_readings_yet')
                : waterQualityStatus,
            style: isNewUser
                ? AppTypography.noReadingsYet
                : AppTypography.cardValueLarge,
            maxLines: 2,
            softWrap: true,
          ),
          4.verticalSpace,
          Text(
            isNewUser
                ? context.getString('first_visit_notice')
                : context.getString(
              'last_checked_day',
              {'day': _formatDate(completedAt)},
            ),
            style: AppTypography.infoText,
          ),
          const Spacer(),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white.withOpacity(.35)),
              ),
              child: SvgPicture.asset(
                isNewUser ? AppAssets.icFlask : AppAssets.icHeart,
                colorFilter: const ColorFilter.mode(
                    AppColors.white, BlendMode.srcIn),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  /// Build pH or Chlorine Metric dynamically from API.
  Widget _buildMetric(
      BuildContext context,
      String key,
      ReadingModel? reading, {
        String? unit,
        required List<double> points,
        required Color lineColor,
      }) {
    final title = context.getString(key);
    final String? displayValue = reading?.value?.toString();
    final bool isOutOfRange = reading?.isOutOfRange ?? false;
    final String statusLabel = _getStatusLabel(reading);

    // Show pending UI if user is new or reading is unavailable.
    return isNewUser || displayValue == null
        ? _pendingMetric(context, title)
        : _readingMetric(
      context,
      title,
      displayValue,
      metricKey: key,
      unit: unit,
      isOutOfRange: isOutOfRange,
      statusLabel: statusLabel,
      points: points,
      lineColor: lineColor,
    );
  }

  Widget _pendingMetric(BuildContext context, String title) => Container(
    height: 102.h,
    width: double.infinity,
    padding: EdgeInsets.all(14.w),
    decoration: _cardDecoration(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTypography.cardTitle),
        4.verticalSpace,
        Row(
          children: [
            Text('—', style: AppTypography.metricValue.copyWith(
              color: AppColors.newUserMetricValue,
            )),
            4.horizontalSpace,
            Flexible(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.newUserMetricPlaceholder,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  context.getString('awaiting_first_visit'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.latestReadings,
                ),
              ),
            ),
          ],
        ),
        8.verticalSpace,
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.newUserMetricChartPlaceholder,
              borderRadius: BorderRadius.circular(6.r),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _readingMetric(
    BuildContext context,
    String title,
    String value, {
    required String metricKey,
    String? unit,
    required bool isOutOfRange,
    required String statusLabel,
    required List<double> points,
    required Color lineColor,
  }) =>
      GestureDetector(
        onTap: () => Navigator.pushNamed(context, Routes.waterTest, arguments: {'firstMetric': metricKey}),
        child: Container(
          constraints: BoxConstraints(minHeight: 108.h),
          width: double.infinity,
          padding: EdgeInsets.all(12.w),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.cardTitle),
              8.verticalSpace,
              Row(
                children: [
                  Text(value, style: AppTypography.metricValue),
                  if (unit != null && unit.isNotEmpty) ...[
                    2.horizontalSpace,
                    Text(unit, style: AppTypography.unitText),
                  ],
                  8.horizontalSpace,
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: isOutOfRange
                          ? AppColors.notificationRed.withOpacity(0.15)
                          : AppColors.phStatusBg,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      statusLabel,
                      style: AppTypography.badgeText.copyWith(
                        color: isOutOfRange
                            ? AppColors.notificationAlertText
                            : AppColors.inRangeGreen,
                      ),
                    ),
                  ),
                ],
              ),
              12.verticalSpace,
              /// Render Sparkline Chart using ReadingTrendPainter
              if (points.length >= 2)
                SizedBox(
                  height: 24.h,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: ReadingTrendPainter(
                      data: points,
                      color: lineColor,
                    ),
                  ),
                )
              else
                Container(
                  height: 24.h,
                  decoration: BoxDecoration(
                    color: AppColors.newUserMetricChartPlaceholder,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                ),
            ],
          ),
        ),
      );

  /// Common Card Decoration.
  BoxDecoration _cardDecoration() => BoxDecoration(
    color: AppColors.white,
    borderRadius: BorderRadius.circular(16.r),
    boxShadow: [
      BoxShadow(
        color: AppColors.cardShadow,
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );

  String _formatDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) {
      return '';
    }

    try {
      final dt = DateTime.parse(rawDate).toLocal();
      return DateFormat('d MMM yyyy').format(dt);
    } catch (_) {
      return rawDate;
    }
  }
}*/