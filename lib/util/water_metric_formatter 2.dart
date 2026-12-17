import 'package:intl/intl.dart';
import '../domain/model/customer_model/customer_home_model.dart';

class WaterMetricFormatter {
  final List<ReadingModel> readings;
  final Map<String, WaterTrendModel>? trends;

  WaterMetricFormatter({
    required this.readings,
    this.trends,
  });

  WaterTrendModel? getTrend(String code) {
    if (trends == null) return null;
    WaterTrendModel? trend = trends![code];
    if (trend == null && code == 'free_chlorine') {
      trend = trends!['chlorine'];
    }
    return trend;
  }

  /// Extracts reading from latestVisit, or synthesizes a ReadingModel from waterTrends
  ReadingModel? getReading(String code) {
    try {
      return readings.firstWhere((r) => r.parameterCode == code);
    } catch (_) {
      final trend = getTrend(code);
      if (trend?.latest != null) {
        return ReadingModel(
          parameterCode: code,
          value: trend!.latest,
          unit: trend.unit,
          isOutOfRange: trend.status != null && trend.status!.toLowerCase() != 'normal',
        );
      }
      return null;
    }
  }

  List<double> getTrendPoints(String code) {
    final trend = getTrend(code);
    if (trend?.points == null || trend!.points!.isEmpty) return [];

    return trend.points!
        .where((p) => p.value != null)
        .map((p) => (p.value!).toDouble())
        .toList();
  }

  String getStatusLabel(ReadingModel? reading) {
    if (reading == null || reading.value == null) {
      return 'Awaiting';
    }

    final code = reading.parameterCode ?? '';
    final trend = getTrend(code);
    if (trend?.statusLabel != null && trend!.statusLabel!.isNotEmpty) {
      return trend.statusLabel!;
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

  static String formatDate(String? rawDate) {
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
}