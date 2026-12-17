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