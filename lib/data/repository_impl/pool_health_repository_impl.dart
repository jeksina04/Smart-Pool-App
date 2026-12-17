import 'package:dio/dio.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../domain/entity/pool_health.dart';
import '../../../domain/model/customer_model/customer_pools_model.dart';
import '../../../domain/model/customer_model/pool_health_model.dart';
import '../../../domain/model/customer_model/water_test_history_model.dart';
import '../../../domain/repo/customer_repo/pool_health_repo.dart';
import '../data_source/remote/dashboard_remote_data_source.dart';
import '../mapper/pool_health_mapper.dart';

class PoolHealthRepositoryImpl implements PoolHealthRepo {
  final DashboardRemoteDataSource remoteDataSource;

  PoolHealthRepositoryImpl(this.remoteDataSource);

  @override
  Future<Result<PoolHealthResModel>> getPoolHealth() => _safeCall(remoteDataSource.getPoolHealth);

  @override
  Future<Result<WaterTestHistoryResModel>> getWaterTestHistory({int weeks = 8}) =>
      _safeCall(() => remoteDataSource.getWaterTestHistory(weeks: weeks));

  @override
  Future<Result<CustomerPoolsResModel>> getCustomerPools() => _safeCall(remoteDataSource.getCustomerPools);

  @override
  Future<Result<PoolHealthEntity>> getPoolHealthData() async {
    try {
      final dto = await remoteDataSource.getPoolHealth();
      if (dto.data == null) return const FailureResult(ServerFailure("No pool health data."));
      return Success(dto.data!.toDomain());
    } on DioException catch (e) {
      return FailureResult(_mapDioException(e));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  Future<Result<T>> _safeCall<T>(Future<T> Function() call) async {
    try {
      final res = await call();
      return Success(res);
    } on DioException catch (e) {
      return FailureResult(_mapDioException(e));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  Failure _mapDioException(DioException e) => ServerFailure(e.message ?? 'Server error');
}