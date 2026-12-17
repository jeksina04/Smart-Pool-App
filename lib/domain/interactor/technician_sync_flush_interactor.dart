import '../model/technician_sync_flush_model.dart';
import '../repo/technician_routes_repo.dart';

class FlushTechnicianSyncQueue {
  final TechnicianRoutesRepo _repo;

  FlushTechnicianSyncQueue(this._repo);

  Future<TechnicianSyncFlushResModel> call({
    required String deviceId,
    int cursor = 0,
    int queueRemaining = 0,
    List<Map<String, dynamic>> items = const [],
    String? idempotencyKey,
  }) {
    return _repo.flushSyncQueue(
      deviceId: deviceId,
      cursor: cursor,
      queueRemaining: queueRemaining,
      items: items,
      idempotencyKey: idempotencyKey,
    );
  }
}
