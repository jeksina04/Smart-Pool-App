import 'package:dio/dio.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_constants.dart' as api_constants;
import 'package:flutter_skeleton/domain/model/technician_badges_model.dart';
import 'package:flutter_skeleton/domain/model/technician_current_shift_model.dart';
import 'package:flutter_skeleton/domain/model/technician_end_of_day_model.dart';
import 'package:flutter_skeleton/domain/model/technician_location_model.dart';
import 'package:flutter_skeleton/domain/model/technician_optimize_route_model.dart';
import 'package:flutter_skeleton/domain/model/technician_sync_flush_model.dart';
import 'package:flutter_skeleton/domain/model/technician_today_routes_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_data_source.dart';

class TechnicianRoutesDataSourceImpl extends TechnicianRoutesDataSource with ApiCaller {
  @override
  Future<TechnicianTodayRoutesResModel> getTodayRoutes() async {
    var data = await execute(
      apiCaller.get(
        url: api_constants.technicianTodayRoutes,
      ),
    );

    return TechnicianTodayRoutesResModel.fromJson(data);
  }

  @override
  Future<TechnicianBadgesResModel> getBadges() async {
    var data = await execute(
      apiCaller.get(
        url: api_constants.technicianBadges,
      ),
    );

    return TechnicianBadgesResModel.fromJson(data);
  }

  @override
  Future<TechnicianCurrentShiftResModel> getCurrentShift() async {
    var data = await execute(
      apiCaller.get(
        url: api_constants.technicianCurrentShift,
      ),
    );

    return TechnicianCurrentShiftResModel.fromJson(data);
  }

  @override
  Future<TechnicianOptimizeRouteResModel> optimizeRoute(String routeId) async {
    var data = await execute(
      apiCaller.post(
        url: '${api_constants.technicianRoutes}/$routeId/optimize',
        data: <String, dynamic>{},
      ),
    );

    return TechnicianOptimizeRouteResModel.fromJson(data);
  }

  @override
  Future<TechnicianUpdateRouteOrderResModel> updateRouteOrder(
    String routeId,
    List<String> stopIds,
  ) async {
    final url = '${api_constants.technicianRoutes}/$routeId/order';
    final body = {'stopIds': stopIds};

    Future<Response> sendOrderRequest() async {
      try {
        return await apiCaller.patch(url: url, data: body);
      } on DioException catch (e) {
        if (e.response?.statusCode == 404 || e.response?.statusCode == 405) {
          try {
            return await apiCaller.post(url: url, data: body);
          } on DioException catch (e2) {
            if (e2.response?.statusCode == 404 ||
                e2.response?.statusCode == 405) {
              return await apiCaller.put(url: url, data: body);
            }
            rethrow;
          }
        }
        rethrow;
      }
    }

    var data = await execute(sendOrderRequest());
    return TechnicianUpdateRouteOrderResModel.fromJson(data);
  }

  Map<String, dynamic>? _idempotencyHeaders(String? idempotencyKey) {
    if (idempotencyKey == null || idempotencyKey.isEmpty) return null;
    return {'Idempotency-Key': idempotencyKey};
  }

  @override
  Future<TechnicianCurrentShiftResModel> clockInShift({
    required String deviceModel,
    String? idempotencyKey,
  }) async {
    var data = await execute(
      apiCaller.post(
        url: api_constants.technicianClockIn,
        data: {'deviceModel': deviceModel},
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );

    return TechnicianCurrentShiftResModel.fromJson(data);
  }

  @override
  Future<TechnicianLocationResModel> sendLocation({
    required double lat,
    required double lng,
    required num accuracyMeters,
    required String capturedAt,
    String? idempotencyKey,
  }) async {
    var data = await execute(
      apiCaller.post(
        url: api_constants.technicianLocation,
        data: {
          'lat': lat,
          'lng': lng,
          'accuracyMeters': accuracyMeters,
          'capturedAt': capturedAt,
        },
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );

    return TechnicianLocationResModel.fromJson(data);
  }

  @override
  Future<TechnicianCurrentShiftResModel> shiftBreak({
    required String action,
    String? reason,
    String? idempotencyKey,
  }) async {
    final body = <String, dynamic>{
      'action': action,
    };
    if (reason != null && reason.isNotEmpty) {
      body['reason'] = reason;
    }

    var data = await execute(
      apiCaller.post(
        url: api_constants.technicianBreak,
        data: body,
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );

    return TechnicianCurrentShiftResModel.fromJson(data);
  }

  @override
  Future<TechnicianEndOfDayResModel> getEndOfDay() async {
    var data = await execute(
      apiCaller.get(
        url: api_constants.technicianEndOfDay,
      ),
    );

    return TechnicianEndOfDayResModel.fromJson(data);
  }

  @override
  Future<TechnicianEndOfDayResModel> clockOutShift({
    String? idempotencyKey,
  }) async {
    var data = await execute(
      apiCaller.post(
        url: api_constants.technicianClockOut,
        data: <String, dynamic>{},
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );

    return TechnicianEndOfDayResModel.fromJson(data);
  }

  @override
  Future<TechnicianSyncFlushResModel> flushSyncQueue({
    required String deviceId,
    required int cursor,
    required int queueRemaining,
    required List<Map<String, dynamic>> items,
    String? idempotencyKey,
  }) async {
    var data = await execute(
      apiCaller.post(
        url: api_constants.technicianSyncFlush,
        data: {
          'deviceId': deviceId,
          'cursor': cursor,
          'queueRemaining': queueRemaining,
          'items': items,
        },
        headers: _idempotencyHeaders(idempotencyKey),
      ),
    );

    return TechnicianSyncFlushResModel.fromJson(data);
  }
}

