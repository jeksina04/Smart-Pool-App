import '../model/technician_visit_start_model.dart';
import '../repo/technician_routes_repo.dart';

class StartTechnicianVisit {
  final TechnicianRoutesRepo _repo;

  StartTechnicianVisit(this._repo);

  Future<TechnicianVisitStartResModel> call({
    required String visitId,
    String? idempotencyKey,
  }) {
    return _repo.startVisit(
      visitId: visitId,
      idempotencyKey: idempotencyKey,
    );
  }
}
