class PoolHealthEntity {
  final double score;
  final String qualityStatus;
  final List<WaterParameterReading> readings;

  const PoolHealthEntity({
    required this.score,
    required this.qualityStatus,
    required this.readings,
  });
}

class WaterParameterReading {
  final String code;
  final double value;
  final String unit;
  final bool isOutOfRange;

  const WaterParameterReading({
    required this.code,
    required this.value,
    required this.unit,
    required this.isOutOfRange,
  });
}