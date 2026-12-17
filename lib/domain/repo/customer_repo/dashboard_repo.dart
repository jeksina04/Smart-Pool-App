import '../../../core/error/result.dart';
import '../../model/customer_model/customer_company_model.dart';
import '../../model/customer_model/customer_home_model.dart';
import '../../model/customer_model/customer_notification_model.dart';
import '../../model/customer_model/service_status_model.dart';
import '../../model/customer_model/switch_company_model.dart';

abstract class DashboardRepo {
  Future<Result<CustomerHomeResModel>> getCustomerHome();

  Future<Result<NotificationResModel>> getNotifications({int limit = 50});

  Future<Result<CustomerCompanyResModel>> getCustomerCompanies();

  Future<Result<void>> markNotificationsRead({String? readThrough, String? notificationId});

  Future<Result<Map<String, dynamic>>> getInvitations();

  Future<Result<Map<String, dynamic>>> acceptInvitation({
    required String id,
  });

  Future<Result<Map<String, dynamic>>> declineInvitation({
    required String id,
  });

  Future<Result<ServiceStatusResModel>> getServiceStatus();

  Future<Result<SwitchCompanyResModel>> switchCompany({
    required String companyId,
    String? idempotencyKey,
  });
}