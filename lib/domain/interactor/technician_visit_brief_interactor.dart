import '../model/technician_visit_brief_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianVisitBrief {
  final TechnicianRoutesRepo _repo;

  GetTechnicianVisitBrief(this._repo);

  Future<TechnicianVisitBriefResModel> call(String visitId) {
    return _repo.getVisitBrief(visitId);
  }
}
