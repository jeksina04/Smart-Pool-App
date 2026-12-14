import 'package:flutter_skeleton/domain/model/customer_model/pool_health_model.dart';
import 'package:flutter_skeleton/domain/model/customer_model/water_test_history_model.dart';

import '../../../domain/model/customer_model/add_on_checkout_model.dart';
import '../../../domain/model/customer_model/add_ons_model.dart';
import '../../../domain/model/customer_model/customer_history_model.dart';
import '../../../domain/model/customer_model/customer_home_model.dart';
import '../../../domain/model/customer_model/customer_invoices_model.dart';
import '../../../domain/model/customer_model/customer_licence_model.dart';
import '../../../domain/model/customer_model/customer_notification_model.dart';
import '../../../domain/model/customer_model/customer_company_model.dart';
import '../../../domain/model/customer_model/customer_plan_model.dart';
import '../../../domain/model/customer_model/customer_pools_model.dart';
import '../../../domain/model/customer_model/customer_profile_model.dart';
import '../../../domain/model/customer_model/logout_model.dart';
import '../../../domain/model/customer_model/quote_model.dart';
import '../../../domain/model/customer_model/rate_visit_model.dart';
import '../../../domain/model/customer_model/scheduled_visits_model.dart';
import '../../../domain/model/customer_model/service_request_model.dart';
import '../../../domain/model/customer_model/service_status_model.dart';
import '../../../domain/model/customer_model/support_chat_model.dart';
import '../../../domain/model/customer_model/support_report_model.dart';
import '../../../domain/model/customer_model/switch_company_model.dart';
import '../../../domain/model/customer_model/technician_profile_model.dart';
import '../../../domain/model/customer_model/upcoming_visit_model.dart';
import '../../../domain/model/customer_model/visit_detail_model.dart';

abstract class CustomerDataSource {
  Future<CustomerHomeResModel> getCustomerHome();
  Future<NotificationResModel> getNotifications({int limit = 50});
  Future<CustomerCompanyResModel> getCustomerCompanies();
  Future<void> markNotificationsRead({String? readThrough, String? notificationId});
  Future<Map<String, dynamic>> getInvitations();
  Future<Map<String, dynamic>> acceptInvitation({required String id});
  Future<Map<String, dynamic>> declineInvitation({required String id});
  Future<PoolHealthResModel> getPoolHealth();
  Future<WaterTestHistoryResModel> getWaterTestHistory({int weeks =8});
  Future<ScheduledVisitsResModel> getScheduledVisits();
  Future<VisitUnavailableResModel> markVisitUnavailable({
    required String visitId,
    required String reason,
    String? note,
    String? idempotencyKey,
  });
  Future<VisitAvailableResModel> markVisitAvailable({
    required String visitId,
    String? idempotencyKey,
  });
  Future<UpcomingVisitResModel> getUpcomingVisitDetail({required String visitId});
  Future<UpcomingVisitResModel> updateVisitNote({
    required String visitId,
    required String note,
    String? idempotencyKey,
  });
  Future<ServiceRequestOptionsResModel> getServiceRequestOptions();
  Future<UploadUrlResModel> getPhotoUploadUrl({required String clientUuid});
  Future<void> uploadPhotoBytes({required String uploadUrl, required List<int> bytes});
  Future<ServiceRequestResModel> createServiceRequest({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  });
  Future<AddOnsResModel> getAddOns();
  Future<AddOnDetailResModel> getAddOnDetail({required String id});
  Future<AddOnQuoteResModel> quoteAddOn({
    required String addOnId,
    String? paymentMethodId,
    String? idempotencyKey,
  });

  Future<AddOnOrderResModel> createAddOnOrder({
    required String addOnId,
    String? paymentMethodId,
    int? acceptedFeeInCents,
    List<String>? photoKeys,
    String? notes,
    String? preferredDate,
    String? idempotencyKey,
  });

  Future<CancelAddOnOrderResModel> cancelAddOnOrder({
    required String workOrderId,
    String? idempotencyKey,
  });

  Future<QuotesResModel> getQuotes();

  Future<ApproveQuoteResModel> approveQuote({
    required String quoteId,
    String? idempotencyKey,
  });

  Future<DeclineQuoteResModel> declineQuote({
    required String quoteId,
    String? reason,
    String? idempotencyKey,
  });

  Future<CustomerHistoryResModel> getCustomerHistory({String? kind, int limit = 20});

  Future<VisitDetailResModel> getVisitDetail({required String visitId});

  Future<RateVisitResModel> rateVisit({
    required String visitId,
    required int rating,
    String? feedback,
    String? idempotencyKey,
  });

  Future<CustomerProfileResModel> getCustomerProfile();
  Future<CustomerPlanResModel> getCustomerPlan();
  Future<CustomerInvoicesResModel> getCustomerInvoices();
  Future<LogoutResModel> logoutUser({required String refreshToken, String? idempotencyKey});
  Future<ServiceStatusResModel> getServiceStatus();
  Future<CustomerLicenceResModel> getCustomerLicence();
  Future<TechnicianProfileResModel> getTechnicianProfile({required String id});

  Future<SupportReportOptionsResModel> getSupportReportOptions();

  Future<CreateSupportReportResModel> createSupportReport({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  });

  Future<SwitchCompanyResModel> switchCompany({
    required String companyId,
    String? idempotencyKey,
  });

  Future<SupportMessagesResModel> getSupportMessages({int limit = 50, String? before});
  Future<SupportSocketAuthResModel> getSupportSocketAuth();
  Future<UploadUrlResModel> getChatPhotoUploadUrl({required String clientUuid});
  Future<SendMessageResModel> sendSupportMessage({
    required String body,
    required String clientUuid,
    String? attachmentStorageKey,
    String? idempotencyKey,
  });
  Future<MarkSupportReadResModel> markSupportRead();
  Future<CustomerPoolsResModel> getCustomerPools();
}