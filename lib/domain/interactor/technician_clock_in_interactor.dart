import '../model/technician_current_shift_model.dart';
import '../repo/technician_routes_repo.dart';

class ClockInTechnicianShift {
  final TechnicianRoutesRepo _repo;

  ClockInTechnicianShift(this._repo);

  Future<TechnicianCurrentShiftResModel> call({
    required String deviceModel,
    String? idempotencyKey,
  }) {
    return _repo.clockInShift(
      deviceModel: deviceModel,
      idempotencyKey: idempotencyKey,
    );
  }
}
