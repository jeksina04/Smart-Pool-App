import 'package:dio/dio.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../domain/model/customer_model/customer_company_model.dart';
import '../../../domain/model/customer_model/customer_home_model.dart';
import '../../../domain/model/customer_model/customer_notification_model.dart';
import '../../../domain/model/customer_model/service_status_model.dart';
import '../../../domain/model/customer_model/switch_company_model.dart';
import '../../../domain/repo/customer_repo/dashboard_repo.dart';
import '../data_source/remote/dashboard_remote_data_source.dart';
import '../data_source/remote/profile_remote_data_source.dart';

class DashboardRepositoryImpl implements DashboardRepo {
  final DashboardRemoteDataSource dashboardDS;
  final ProfileRemoteDataSource profileDS;

  DashboardRepositoryImpl({
    required this.dashboardDS,
    required this.profileDS,
  });

  @override
  Future<Result<CustomerHomeResModel>> getCustomerHome() => _safeCall(dashboardDS.getCustomerHome);

  @override
  Future<Result<NotificationResModel>> getNotifications({int limit = 50}) =>
      _safeCall(() => dashboardDS.getNotifications(limit: limit));

  @override
  Future<Result<CustomerCompanyResModel>> getCustomerCompanies() => _safeCall(dashboardDS.getCustomerCompanies);

  @override
  Future<Result<void>> markNotificationsRead({String? readThrough, String? notificationId}) =>
      _safeCall(() => dashboardDS.markNotificationsRead(readThrough: readThrough, notificationId: notificationId));

  @override
  Future<Result<Map<String, dynamic>>> getInvitations() => _safeCall(dashboardDS.getInvitations);

  @override
  Future<Result<Map<String, dynamic>>> acceptInvitation({required String id}) =>
      _safeCall(() => dashboardDS.acceptInvitation(id: id));

  @override
  Future<Result<Map<String, dynamic>>> declineInvitation({required String id}) =>
      _safeCall(() => dashboardDS.declineInvitation(id: id));

  @override
  Future<Result<ServiceStatusResModel>> getServiceStatus() => _safeCall(profileDS.getServiceStatus);

  @override
  Future<Result<SwitchCompanyResModel>> switchCompany({required String companyId, String? idempotencyKey}) =>
      _safeCall(() => profileDS.switchCompany(companyId: companyId, idempotencyKey: idempotencyKey));

  Future<Result<T>> _safeCall<T>(Future<T> Function() call) async {
    try {
      final res = await call();
      return Success(res);
    } on DioException catch (e) {
      return FailureResult(_mapDioException(e));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  Failure _mapDioException(DioException e) => ServerFailure(e.message ?? 'Server error');
}