import 'package:dio/dio.dart';
import '../../../../data/api/api_caller.dart';
import '../../../../data/api/api_constants.dart' as api_constants;
import '../../../domain/model/customer_model/customer_company_model.dart';
import '../../../domain/model/customer_model/customer_home_model.dart';
import '../../../domain/model/customer_model/customer_notification_model.dart';
import '../../../domain/model/customer_model/customer_pools_model.dart';
import '../../../domain/model/customer_model/pool_health_model.dart';
import '../../../domain/model/customer_model/water_test_history_model.dart';
import '../../../util/uuid_util.dart';

abstract class DashboardRemoteDataSource {
  Future<CustomerHomeResModel> getCustomerHome();
  Future<NotificationResModel> getNotifications({int limit = 50});
  Future<CustomerCompanyResModel> getCustomerCompanies();
  Future<void> markNotificationsRead({String? readThrough, String? notificationId});
  Future<Map<String, dynamic>> getInvitations();
  Future<Map<String, dynamic>> acceptInvitation({required String id});
  Future<Map<String, dynamic>> declineInvitation({required String id});
  Future<PoolHealthResModel> getPoolHealth();
  Future<WaterTestHistoryResModel> getWaterTestHistory({int weeks = 8});
  Future<CustomerPoolsResModel> getCustomerPools();
}

class DashboardRemoteDataSourceImpl with ApiCaller implements DashboardRemoteDataSource {
  @override
  Future<CustomerHomeResModel> getCustomerHome() async {
    final data = await execute(apiCaller.get(url: api_constants.customerHome));
    return CustomerHomeResModel.fromJson(data);
  }

  @override
  Future<NotificationResModel> getNotifications({int limit = 50}) async {
    final data = await execute(
      apiCaller.get(
        url: api_constants.customerNotifications,
        queryParams: {'limit': limit},
      ),
    );
    return NotificationResModel.fromJson(data);
  }

  @override
  Future<CustomerCompanyResModel> getCustomerCompanies() async {
    final data = await execute(apiCaller.get(url: api_constants.customerCompanies));
    return CustomerCompanyResModel.fromJson(data);
  }

  @override
  Future<void> markNotificationsRead({String? readThrough, String? notificationId}) async {
    final key = UuidUtil.generateV4();
    final options = Options(headers: {'Idempotency-Key': key});

    final Map<String, dynamic> body = {};
    if (notificationId != null && notificationId.isNotEmpty) {
      body['notificationId'] = notificationId;
    }
    if (readThrough != null && readThrough.isNotEmpty) {
      body['readThrough'] = readThrough;
    }

    await execute(
      apiCaller.post(
        url: api_constants.customerNotificationsRead,
        data: body,
        options: options,
      ),
    );
  }

  @override
  Future<Map<String, dynamic>> getInvitations() async {
    final data = await execute(apiCaller.get(url: api_constants.customerInvitations));
    return data is Map<String, dynamic> ? data : {};
  }

  @override
  Future<Map<String, dynamic>> acceptInvitation({required String id}) async {
    final key = 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});
    final data = await execute(
      apiCaller.post(
        url: '${api_constants.customerInvitations}/$id/accept',
        data: {},
        options: options,
      ),
    );
    return data is Map<String, dynamic> ? data : {};
  }

  @override
  Future<Map<String, dynamic>> declineInvitation({required String id}) async {
    final key = 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});
    final data = await execute(
      apiCaller.post(
        url: '${api_constants.customerInvitations}/$id/decline',
        data: {},
        options: options,
      ),
    );
    return data is Map<String, dynamic> ? data : {};
  }

  @override
  Future<PoolHealthResModel> getPoolHealth() async {
    final data = await execute(apiCaller.get(url: api_constants.customerPoolHealth));
    return PoolHealthResModel.fromJson(data);
  }

  @override
  Future<WaterTestHistoryResModel> getWaterTestHistory({int weeks = 8}) async {
    final data = await execute(
      apiCaller.get(
        url: api_constants.customerReadingsHistory,
        queryParams: {'weeks': weeks},
      ),
    );
    return WaterTestHistoryResModel.fromJson(data);
  }

  @override
  Future<CustomerPoolsResModel> getCustomerPools() async {
    final data = await execute(apiCaller.get(url: api_constants.customerPools));
    return CustomerPoolsResModel.fromJson(data);
  }
}