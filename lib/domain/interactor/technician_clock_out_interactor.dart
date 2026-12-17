import '../model/technician_end_of_day_model.dart';
import '../repo/technician_routes_repo.dart';

class ClockOutTechnicianShift {
  final TechnicianRoutesRepo _repo;

  ClockOutTechnicianShift(this._repo);

  Future<TechnicianEndOfDayResModel> call({String? idempotencyKey}) {
    return _repo.clockOutShift(idempotencyKey: idempotencyKey);
  }
}
