import '../model/technician_on_my_way_model.dart';
import '../repo/technician_routes_repo.dart';

class SendTechnicianOnMyWay {
  final TechnicianRoutesRepo _repo;

  SendTechnicianOnMyWay(this._repo);

  Future<TechnicianOnMyWayResModel> call({
    required String visitId,
    int etaMinutes = 12,
    String channel = 'sms',
    String? idempotencyKey,
  }) {
    return _repo.sendOnMyWay(
      visitId: visitId,
      etaMinutes: etaMinutes,
      channel: channel,
      idempotencyKey: idempotencyKey,
    );
  }
}
