import '../model/technician_pool_equipment_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianPoolEquipment {
  final TechnicianRoutesRepo _repo;

  GetTechnicianPoolEquipment(this._repo);

  Future<TechnicianPoolEquipmentResModel> call(String poolId) {
    return _repo.getPoolEquipment(poolId);
  }
}

class AddTechnicianPoolEquipment {
  final TechnicianRoutesRepo _repo;

  AddTechnicianPoolEquipment(this._repo);

  Future<CreatePoolEquipmentResModel> call({
    required String poolId,
    required String equipmentType,
    String? manufacturer,
    String? model,
    String? serialNumber,
    String? installedDate,
    String? warrantyExpiresDate,
    String? dataPlatePhotoKey,
    String? idempotencyKey,
  }) {
    return _repo.addPoolEquipment(
      poolId: poolId,
      equipmentType: equipmentType,
      manufacturer: manufacturer,
      model: model,
      serialNumber: serialNumber,
      installedDate: installedDate,
      warrantyExpiresDate: warrantyExpiresDate,
      dataPlatePhotoKey: dataPlatePhotoKey,
      idempotencyKey: idempotencyKey,
    );
  }
}
