import '../model/technician_end_of_day_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianEndOfDay {
  final TechnicianRoutesRepo _repo;

  GetTechnicianEndOfDay(this._repo);

  Future<TechnicianEndOfDayResModel> call() {
    return _repo.getEndOfDay();
  }
}
