import '../../domain/entity/pool_health.dart';
import '../../domain/model/customer_model/pool_health_model.dart';

extension PoolHealthDataMapper on PoolHealthData {
  PoolHealthEntity toDomain() {
    return PoolHealthEntity(
      score: (score ?? 0).toDouble(),
      qualityStatus: status ?? 'awaiting',
      readings: readings?.map((r) => WaterParameterReading(
        code: r.parameterCode ?? '',
        value: (r.value ?? 0).toDouble(),
        unit: r.unit ?? '',
        isOutOfRange: r.isOutOfRange ?? false,
      )).toList() ?? [],
    );
  }
}