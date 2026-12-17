import '../model/technician_visit_detail_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianVisitDetail {
  final TechnicianRoutesRepo _repo;

  GetTechnicianVisitDetail(this._repo);

  Future<TechnicianVisitDetailResModel> call(String visitId) {
    return _repo.getVisitDetail(visitId);
  }
}
