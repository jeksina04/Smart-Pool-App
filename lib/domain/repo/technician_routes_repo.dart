import '../model/technician_badges_model.dart';
import '../model/technician_current_shift_model.dart';
import '../model/technician_end_of_day_model.dart';
import '../model/technician_location_model.dart';
import '../model/technician_optimize_route_model.dart';
import '../model/technician_sync_flush_model.dart';
import '../model/technician_today_routes_model.dart';
import 'technician_routes_data_source.dart';

class TechnicianRoutesRepo {
  final TechnicianRoutesDataSource dataSource;

  TechnicianRoutesRepo(this.dataSource);

  Future<TechnicianTodayRoutesResModel> getTodayRoutes() {
    return dataSource.getTodayRoutes();
  }

  Future<TechnicianBadgesResModel> getBadges() {
    return dataSource.getBadges();
  }

  Future<TechnicianCurrentShiftResModel> getCurrentShift() {
    return dataSource.getCurrentShift();
  }

  Future<TechnicianOptimizeRouteResModel> optimizeRoute(String routeId) {
    return dataSource.optimizeRoute(routeId);
  }

  Future<TechnicianUpdateRouteOrderResModel> updateRouteOrder(
    String routeId,
    List<String> stopIds,
  ) {
    return dataSource.updateRouteOrder(routeId, stopIds);
  }

  Future<TechnicianCurrentShiftResModel> clockInShift({
    required String deviceModel,
    String? idempotencyKey,
  }) {
    return dataSource.clockInShift(
      deviceModel: deviceModel,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<TechnicianLocationResModel> sendLocation({
    required double lat,
    required double lng,
    required num accuracyMeters,
    required String capturedAt,
    String? idempotencyKey,
  }) {
    return dataSource.sendLocation(
      lat: lat,
      lng: lng,
      accuracyMeters: accuracyMeters,
      capturedAt: capturedAt,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<TechnicianCurrentShiftResModel> shiftBreak({
    required String action,
    String? reason,
    String? idempotencyKey,
  }) {
    return dataSource.shiftBreak(
      action: action,
      reason: reason,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<TechnicianEndOfDayResModel> getEndOfDay() {
    return dataSource.getEndOfDay();
  }

  Future<TechnicianEndOfDayResModel> clockOutShift({
    String? idempotencyKey,
  }) {
    return dataSource.clockOutShift(idempotencyKey: idempotencyKey);
  }

  Future<TechnicianSyncFlushResModel> flushSyncQueue({
    required String deviceId,
    required int cursor,
    required int queueRemaining,
    required List<Map<String, dynamic>> items,
    String? idempotencyKey,
  }) {
    return dataSource.flushSyncQueue(
      deviceId: deviceId,
      cursor: cursor,
      queueRemaining: queueRemaining,
      items: items,
      idempotencyKey: idempotencyKey,
    );
  }
}

