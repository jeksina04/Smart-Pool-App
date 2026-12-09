import '../model/technician_visit_report_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianVisitReport {
  final TechnicianRoutesRepo _repo;

  GetTechnicianVisitReport(this._repo);

  Future<TechnicianVisitReportResModel> call(String visitId) {
    return _repo.getVisitReport(visitId);
  }
}
