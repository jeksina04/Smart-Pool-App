import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../domain/model/customer_model/customer_home_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import '../../../../../util/water_metric_formatter.dart';
import '../../../../service/navigation.dart';
import '../../water_test/widgets/reading_chart_card.dart';

class MetricTile extends StatelessWidget {
  final bool isNewUser;
  final String titleKey;
  final ReadingModel? reading;
  final String? unit;
  final List<double> points;
  final Color lineColor;
  final WaterMetricFormatter formatter;

  const MetricTile({
    super.key,
    required this.isNewUser,
    required this.titleKey,
    required this.reading,
    this.unit,
    required this.points,
    required this.lineColor,
    required this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    final title = context.getString(titleKey);
    final String? displayValue = reading?.value?.toString();
    final bool isOutOfRange = reading?.isOutOfRange ?? false;
    final String statusLabel = formatter.getStatusLabel(reading);

    return isNewUser || displayValue == null
        ? _pendingMetric(context, title)
        : _readingMetric(
      context,
      title,
      displayValue,
      metricKey: titleKey,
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
            Text(
              '—',
              style: AppTypography.metricValue.copyWith(
                color: AppColors.newUserMetricValue,
              ),
            ),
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
                  4.horizontalSpace,
                  Flexible(
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: isOutOfRange
                            ? AppColors.notificationRed.withOpacity(0.15)
                            : AppColors.phStatusBg,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        statusLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.badgeText.copyWith(
                          color: isOutOfRange
                              ? AppColors.notificationAlertText
                              : AppColors.inRangeGreen,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              12.verticalSpace,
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

  BoxDecoration _cardDecoration() => BoxDecoration(
    color: AppColors.white,
    borderRadius: BorderRadius.circular(16.r),
    boxShadow: const [
      BoxShadow(
        color: AppColors.cardShadow,
        blurRadius: 8,
        offset: Offset(0, 2),
      ),
    ],
  );
}