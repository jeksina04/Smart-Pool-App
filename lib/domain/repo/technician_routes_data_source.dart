import '../model/technician_badges_model.dart';
import '../model/technician_current_shift_model.dart';
import '../model/technician_end_of_day_model.dart';
import '../model/technician_location_model.dart';
import '../model/technician_optimize_route_model.dart';
import '../model/technician_sync_flush_model.dart';
import '../model/technician_today_routes_model.dart';

abstract class TechnicianRoutesDataSource {
  Future<TechnicianTodayRoutesResModel> getTodayRoutes();
  Future<TechnicianBadgesResModel> getBadges();
  Future<TechnicianCurrentShiftResModel> getCurrentShift();
  Future<TechnicianOptimizeRouteResModel> optimizeRoute(String routeId);
  Future<TechnicianUpdateRouteOrderResModel> updateRouteOrder(
    String routeId,
    List<String> stopIds,
  );
  Future<TechnicianCurrentShiftResModel> clockInShift({
    required String deviceModel,
    String? idempotencyKey,
  });
  Future<TechnicianLocationResModel> sendLocation({
    required double lat,
    required double lng,
    required num accuracyMeters,
    required String capturedAt,
    String? idempotencyKey,
  });
  Future<TechnicianCurrentShiftResModel> shiftBreak({
    required String action,
    String? reason,
    String? idempotencyKey,
  });
  Future<TechnicianEndOfDayResModel> getEndOfDay();
  Future<TechnicianEndOfDayResModel> clockOutShift({
    String? idempotencyKey,
  });
  Future<TechnicianSyncFlushResModel> flushSyncQueue({
    required String deviceId,
    required int cursor,
    required int queueRemaining,
    required List<Map<String, dynamic>> items,
    String? idempotencyKey,
  });
}

