import '../model/technician_visit_tools_model.dart';
import '../repo/technician_routes_repo.dart';

class CalculateWaterLsi {
  final TechnicianRoutesRepo _repo;

  CalculateWaterLsi(this._repo);

  Future<TechnicianWaterLsiResModel> call({
    required double ph,
    required num temperatureF,
    required num calciumHardness,
    required num totalAlkalinity,
    required num cya,
    num? salt,
    String? idempotencyKey,
  }) {
    return _repo.calculateWaterLsi(
      ph: ph,
      temperatureF: temperatureF,
      calciumHardness: calciumHardness,
      totalAlkalinity: totalAlkalinity,
      cya: cya,
      salt: salt,
      idempotencyKey: idempotencyKey,
    );
  }
}
