import '../model/technician_current_shift_model.dart';
import '../repo/technician_routes_repo.dart';

class TechnicianShiftBreak {
  final TechnicianRoutesRepo _repo;

  TechnicianShiftBreak(this._repo);

  Future<TechnicianCurrentShiftResModel> call({
    required String action,
    String? reason,
    String? idempotencyKey,
  }) {
    return _repo.shiftBreak(
      action: action,
      reason: reason,
      idempotencyKey: idempotencyKey,
    );
  }
}
