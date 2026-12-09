import '../model/technician_visit_detail_model.dart';
import '../repo/technician_routes_repo.dart';

class PatchTechnicianVisit {
  final TechnicianRoutesRepo _repo;

  PatchTechnicianVisit(this._repo);

  Future<TechnicianVisitDetailResModel> call({
    required String visitId,
    required List<Map<String, dynamic>> checklistItems,
    String? ifMatchEtag,
    String? idempotencyKey,
  }) {
    return _repo.patchVisitChecklist(
      visitId: visitId,
      checklistItems: checklistItems,
      ifMatchEtag: ifMatchEtag,
      idempotencyKey: idempotencyKey,
    );
  }
}
