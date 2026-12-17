import '../model/technician_visit_complete_model.dart';
import '../repo/technician_routes_repo.dart';

class CompleteTechnicianVisit {
  final TechnicianRoutesRepo _repo;

  CompleteTechnicianVisit(this._repo);

  Future<CompleteVisitResModel> call({
    required String visitId,
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) {
    return _repo.completeVisit(
      visitId: visitId,
      body: body,
      idempotencyKey: idempotencyKey,
    );
  }
}

class EmailTechnicianVisitReport {
  final TechnicianRoutesRepo _repo;

  EmailTechnicianVisitReport(this._repo);

  Future<VisitReportEmailSendResModel> call({
    required String visitId,
    List<String>? to,
    String? idempotencyKey,
  }) {
    return _repo.emailVisitReport(
      visitId: visitId,
      to: to,
      idempotencyKey: idempotencyKey,
    );
  }
}
