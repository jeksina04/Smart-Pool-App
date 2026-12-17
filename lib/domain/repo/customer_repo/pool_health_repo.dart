import '../../../core/error/result.dart';
import '../../entity/pool_health.dart';
import '../../model/customer_model/customer_pools_model.dart';
import '../../model/customer_model/pool_health_model.dart';
import '../../model/customer_model/water_test_history_model.dart';

abstract class PoolHealthRepo {
  Future<Result<PoolHealthResModel>> getPoolHealth();

  Future<Result<WaterTestHistoryResModel>> getWaterTestHistory({
    int weeks = 8,
  });

  Future<Result<CustomerPoolsResModel>> getCustomerPools();

  Future<Result<PoolHealthEntity>> getPoolHealthData();
}