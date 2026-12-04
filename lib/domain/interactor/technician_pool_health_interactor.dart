import '../model/technician_pool_health_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianPoolHealth {
  final TechnicianRoutesRepo _repo;

  GetTechnicianPoolHealth(this._repo);

  Future<TechnicianPoolHealthResModel> call(String poolId) {
    return _repo.getPoolHealth(poolId);
  }
}
