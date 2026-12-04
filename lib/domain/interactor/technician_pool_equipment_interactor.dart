import '../model/technician_pool_equipment_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianPoolEquipment {
  final TechnicianRoutesRepo _repo;

  GetTechnicianPoolEquipment(this._repo);

  Future<TechnicianPoolEquipmentResModel> call(String poolId) {
    return _repo.getPoolEquipment(poolId);
  }
}
