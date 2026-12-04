import '../model/technician_equipment_detail_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianEquipmentDetail {
  final TechnicianRoutesRepo _repo;

  GetTechnicianEquipmentDetail(this._repo);

  Future<TechnicianEquipmentDetailResModel> call(String equipmentId) {
    return _repo.getEquipmentDetail(equipmentId);
  }
}
