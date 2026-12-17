import '../../../core/error/result.dart';
import '../../entity/customer_profile.dart';
import '../../model/customer_model/customer_history_model.dart';
import '../../model/customer_model/customer_invoices_model.dart';
import '../../model/customer_model/customer_licence_model.dart';
import '../../model/customer_model/customer_plan_model.dart';
import '../../model/customer_model/customer_profile_model.dart';
import '../../model/customer_model/delete_account_model.dart';
import '../../model/customer_model/logout_model.dart';

abstract class ProfileRepo {
  Future<Result<CustomerProfileResModel>> getCustomerProfile();

  Future<Result<CustomerPlanResModel>> getCustomerPlan();

  Future<Result<CustomerInvoicesResModel>> getCustomerInvoices();

  Future<Result<CustomerLicenceResModel>> getCustomerLicence();

  Future<Result<CustomerHistoryResModel>> getCustomerHistory({
    String? kind,
    int limit = 20,
  });

  Future<Result<LogoutResModel>> logoutUser({
    required String refreshToken,
    String? idempotencyKey,
  });

  Future<Result<DeleteAccountResModel>> deleteAccount({
    required String idempotencyKey,
  });

  Future<Result<CustomerProfileEntity>> getCustomerProfileData();
}