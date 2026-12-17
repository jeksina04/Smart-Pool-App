import '../model/technician_current_shift_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianCurrentShift {
  final TechnicianRoutesRepo repo;

  GetTechnicianCurrentShift(this.repo);

  Future<TechnicianCurrentShiftResModel> call() {
    return repo.getCurrentShift();
  }
}
