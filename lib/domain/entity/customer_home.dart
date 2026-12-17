class CustomerHome {
  final String customerName;
  final String? companyId;
  final String? companyName;
  final bool isCompanySuspended;
  final List<CustomerPool> pools;
  final double healthScore;
  final String waterQualityStatus;
  final UpcomingVisitEntity? upcomingVisit;
  final Map<String, WaterTrendEntity> waterTrends;

  const CustomerHome({
    required this.customerName,
    this.companyId,
    this.companyName,
    this.isCompanySuspended = false,
    required this.pools,
    required this.healthScore,
    required this.waterQualityStatus,
    this.upcomingVisit,
    required this.waterTrends,
  });
}

class CustomerPool {
  final String id;
  final String name;
  final double volumeGallons;
  final String sanitizerType;

  const CustomerPool({
    required this.id,
    required this.name,
    this.volumeGallons = 0.0,
    this.sanitizerType = '',
  });
}

class UpcomingVisitEntity {
  final String id;
  final String scheduledDate;
  final String estimatedArrival;
  final String serviceType;
  final String technicianName;

  const UpcomingVisitEntity({
    required this.id,
    required this.scheduledDate,
    required this.estimatedArrival,
    required this.serviceType,
    required this.technicianName,
  });
}

class WaterTrendEntity {
  final String parameterCode;
  final String label;
  final String unit;
  final double latestValue;
  final List<double> values;

  const WaterTrendEntity({
    required this.parameterCode,
    required this.label,
    required this.unit,
    required this.latestValue,
    required this.values,
  });
}