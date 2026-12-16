import '../model/technician_help_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianHelp {
  final TechnicianRoutesRepo _repo;

  GetTechnicianHelp(this._repo);

  Future<TechnicianHelpResModel> call() => _repo.getHelpSupport();

  Future<TechnicianHelpResModel> invoke() => _repo.getHelpSupport();
}

class ReportTechnicianProblem {
  final TechnicianRoutesRepo _repo;

  ReportTechnicianProblem(this._repo);

  Future<TechnicianProblemReportResModel> call({
    required String description,
    required String appVersion,
    required String platform,
    Map<String, dynamic>? syncSnapshot,
    String? idempotencyKey,
  }) =>
      _repo.reportProblem(
        description: description,
        appVersion: appVersion,
        platform: platform,
        syncSnapshot: syncSnapshot,
        idempotencyKey: idempotencyKey,
      );
}
