import '../model/technician_visit_tools_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianDosageRecommendation {
  final TechnicianRoutesRepo _repo;

  GetTechnicianDosageRecommendation(this._repo);

  Future<TechnicianDosageResModel> call({
    required String visitId,
    required List<Map<String, dynamic>> readings,
    num? waterTempF,
    String? idempotencyKey,
  }) {
    return _repo.getDosageRecommendation(
      visitId: visitId,
      readings: readings,
      waterTempF: waterTempF,
      idempotencyKey: idempotencyKey,
    );
  }
}
