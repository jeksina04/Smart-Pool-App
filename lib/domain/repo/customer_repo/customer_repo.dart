import '../../../core/error/result.dart';
import '../../entity/customer_profile.dart';
import '../../entity/pool_health.dart';
import '../../entity/scheduled_visit.dart';
import '../../model/customer_model/add_on_checkout_model.dart';
import '../../model/customer_model/add_ons_model.dart';
import '../../model/customer_model/customer_company_model.dart';
import '../../model/customer_model/customer_history_model.dart';
import '../../model/customer_model/customer_home_model.dart';
import '../../model/customer_model/customer_invoices_model.dart';
import '../../model/customer_model/customer_licence_model.dart';
import '../../model/customer_model/customer_notification_model.dart';
import '../../model/customer_model/customer_plan_model.dart';
import '../../model/customer_model/customer_pools_model.dart';
import '../../model/customer_model/customer_profile_model.dart';
import '../../model/customer_model/logout_model.dart';
import '../../model/customer_model/pool_health_model.dart';
import '../../model/customer_model/quote_model.dart';
import '../../model/customer_model/rate_visit_model.dart';
import '../../model/customer_model/scheduled_visits_model.dart';
import '../../model/customer_model/service_request_model.dart';
import '../../model/customer_model/service_status_model.dart';
import '../../model/customer_model/support_chat_model.dart';
import '../../model/customer_model/support_report_model.dart';
import '../../model/customer_model/switch_company_model.dart';
import '../../model/customer_model/technician_profile_model.dart';
import '../../model/customer_model/upcoming_visit_model.dart';
import '../../model/customer_model/visit_detail_model.dart';
import '../../model/customer_model/water_test_history_model.dart';

abstract class CustomerRepo {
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

  Future<Result<PoolHealthResModel>> getPoolHealth();

  Future<Result<WaterTestHistoryResModel>> getWaterTestHistory({
    int weeks = 8,
  });

  Future<Result<ScheduledVisitsResModel>> getScheduledVisits();

  Future<Result<VisitUnavailableResModel>> markVisitUnavailable({
    required String visitId,
    required String reason,
    String? note,
    String? idempotencyKey,
  });

  Future<Result<VisitAvailableResModel>> markVisitAvailable({
    required String visitId,
    String? idempotencyKey,
  });

  Future<Result<UpcomingVisitResModel>> getUpcomingVisitDetail({
    required String visitId,
  });

  Future<Result<UpcomingVisitResModel>> updateVisitNote({
    required String visitId,
    required String note,
    String? idempotencyKey,
  });

  Future<Result<ServiceRequestResModel>> createServiceRequest({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  });

  Future<Result<ServiceRequestOptionsResModel>> getServiceRequestOptions();

  Future<Result<UploadUrlResModel>> getPhotoUploadUrl({
    required String clientUuid,
  });

  Future<Result<void>> uploadPhotoBytes({
    required String uploadUrl,
    required List<int> bytes,
  });

  Future<Result<AddOnsResModel>> getAddOns();

  Future<Result<AddOnDetailResModel>> getAddOnDetail({
    required String id,
  });

  Future<Result<AddOnQuoteResModel>> quoteAddOn({
    required String addOnId,
    String? paymentMethodId,
    String? idempotencyKey,
  });

  Future<Result<AddOnOrderResModel>> createAddOnOrder({
    required String addOnId,
    String? paymentMethodId,
    int? acceptedFeeInCents,
    List<String>? photoKeys,
    String? notes,
    String? preferredDate,
    String? idempotencyKey,
  });

  Future<Result<CancelAddOnOrderResModel>> cancelAddOnOrder({
    required String workOrderId,
    String? idempotencyKey,
  });

  Future<Result<QuotesResModel>> getQuotes();

  Future<Result<ApproveQuoteResModel>> approveQuote({
    required String quoteId,
    String? idempotencyKey,
  });

  Future<Result<DeclineQuoteResModel>> declineQuote({
    required String quoteId,
    String? reason,
    String? idempotencyKey,
  });

  Future<Result<CustomerHistoryResModel>> getCustomerHistory({
    String? kind,
    int limit = 20,
  });

  Future<Result<VisitDetailResModel>> getVisitDetail({
    required String visitId,
  });

  Future<Result<RateVisitResModel>> rateVisit({
    required String visitId,
    required int rating,
    String? feedback,
    String? idempotencyKey,
  });

  Future<Result<CustomerProfileResModel>> getCustomerProfile();

  Future<Result<CustomerPlanResModel>> getCustomerPlan();

  Future<Result<CustomerInvoicesResModel>> getCustomerInvoices();

  Future<Result<LogoutResModel>> logoutUser({
    required String refreshToken,
    String? idempotencyKey,
  });

  Future<Result<ServiceStatusResModel>> getServiceStatus();

  Future<Result<CustomerLicenceResModel>> getCustomerLicence();

  Future<Result<TechnicianProfileResModel>> getTechnicianProfile({
    required String id,
  });

  Future<Result<SupportReportOptionsResModel>> getSupportReportOptions();

  Future<Result<CreateSupportReportResModel>> createSupportReport({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  });

  Future<Result<SwitchCompanyResModel>> switchCompany({
    required String companyId,
    String? idempotencyKey,
  });

  Future<Result<SupportMessagesResModel>> getSupportMessages({
    int limit = 50,
    String? before,
  });

  Future<Result<SupportSocketAuthResModel>> getSupportSocketAuth();

  Future<Result<UploadUrlResModel>> getChatPhotoUploadUrl({
    required String clientUuid,
  });

  Future<Result<SendMessageResModel>> sendSupportMessage({
    required String body,
    required String clientUuid,
    String? attachmentStorageKey,
    String? idempotencyKey,
  });

  Future<Result<MarkSupportReadResModel>> markSupportRead();

  Future<Result<CustomerPoolsResModel>> getCustomerPools();

  Future<Result<ScheduledVisitsEntity>> getScheduledVisitsData();
  Future<Result<PoolHealthEntity>> getPoolHealthData();
  Future<Result<CustomerProfileEntity>> getCustomerProfileData();
}

/*import '../../model/customer_model/add_on_checkout_model.dart';
import '../../model/customer_model/add_ons_model.dart';
import '../../model/customer_model/customer_history_model.dart';
import '../../model/customer_model/customer_home_model.dart';
import '../../model/customer_model/customer_invoices_model.dart';
import '../../model/customer_model/customer_licence_model.dart';
import '../../model/customer_model/customer_notification_model.dart';
import '../../model/customer_model/customer_company_model.dart';
import '../../model/customer_model/customer_plan_model.dart';
import '../../model/customer_model/customer_pools_model.dart';
import '../../model/customer_model/customer_profile_model.dart';
import '../../model/customer_model/logout_model.dart';
import '../../model/customer_model/pool_health_model.dart';
import '../../model/customer_model/quote_model.dart';
import '../../model/customer_model/rate_visit_model.dart';
import '../../model/customer_model/scheduled_visits_model.dart';
import '../../model/customer_model/service_request_model.dart';
import '../../model/customer_model/service_status_model.dart';
import '../../model/customer_model/support_chat_model.dart';
import '../../model/customer_model/support_report_model.dart';
import '../../model/customer_model/switch_company_model.dart';
import '../../model/customer_model/technician_profile_model.dart';
import '../../model/customer_model/upcoming_visit_model.dart';
import '../../model/customer_model/visit_detail_model.dart';
import '../../model/customer_model/water_test_history_model.dart';
import '../../../data/data_source/remote/customer_data_source.dart';

class CustomerRepo {
  final CustomerDataSource customerDataSource;

  CustomerRepo(this.customerDataSource);

  Future<CustomerHomeResModel> getCustomerHome() {
    return customerDataSource.getCustomerHome();
  }

  Future<NotificationResModel> getNotifications({int limit = 50}) {
    return customerDataSource.getNotifications(limit: limit);
  }

  Future<CustomerCompanyResModel> getCustomerCompanies() {
    return customerDataSource.getCustomerCompanies();
  }

  Future<void> markNotificationsRead() => customerDataSource.markNotificationsRead();

  Future<Map<String, dynamic>> getInvitations() => customerDataSource.getInvitations();

  Future<Map<String, dynamic>> acceptInvitation({required String id}) => customerDataSource.acceptInvitation(id: id);

  Future<Map<String, dynamic>> declineInvitation({required String id}) => customerDataSource.declineInvitation(id: id);

  Future<PoolHealthResModel> getPoolHealth() => customerDataSource.getPoolHealth();

  Future<WaterTestHistoryResModel> getWaterTestHistory({int weeks = 8}) {
    return customerDataSource.getWaterTestHistory(weeks: weeks);
  }

  Future<ScheduledVisitsResModel> getScheduledVisits() {
    return customerDataSource.getScheduledVisits();
  }

  Future<VisitUnavailableResModel> markVisitUnavailable({
    required String visitId,
    required String reason,
    String? note,
    String? idempotencyKey,
  }) {
    return customerDataSource.markVisitUnavailable(
      visitId: visitId,
      reason: reason,
      note: note,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<VisitAvailableResModel> markVisitAvailable({
    required String visitId,
    String? idempotencyKey,
  }) {
    return customerDataSource.markVisitAvailable(
      visitId: visitId,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<UpcomingVisitResModel> getUpcomingVisitDetail({required String visitId}) {
    return customerDataSource.getUpcomingVisitDetail(visitId: visitId);
  }

  Future<UpcomingVisitResModel> updateVisitNote({
    required String visitId,
    required String note,
    String? idempotencyKey,
  }) {
    return customerDataSource.updateVisitNote(
      visitId: visitId,
      note: note,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<ServiceRequestResModel> createServiceRequest({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) {
    return customerDataSource.createServiceRequest(
      body: body,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<ServiceRequestOptionsResModel> getServiceRequestOptions() {
    return customerDataSource.getServiceRequestOptions();
  }

  Future<UploadUrlResModel> getPhotoUploadUrl({required String clientUuid}) {
    return customerDataSource.getPhotoUploadUrl(clientUuid: clientUuid);
  }

  Future<void> uploadPhotoBytes({required String uploadUrl, required List<int> bytes}) {
    return customerDataSource.uploadPhotoBytes(uploadUrl: uploadUrl, bytes: bytes);
  }

  Future<AddOnsResModel> getAddOns() {
    return customerDataSource.getAddOns();
  }

  Future<AddOnDetailResModel> getAddOnDetail({required String id}) {
    return customerDataSource.getAddOnDetail(id: id);
  }

  Future<AddOnQuoteResModel> quoteAddOn({
    required String addOnId,
    String? paymentMethodId,
    String? idempotencyKey,
  }) {
    return customerDataSource.quoteAddOn(
      addOnId: addOnId,
      paymentMethodId: paymentMethodId,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<AddOnOrderResModel> createAddOnOrder({
    required String addOnId,
    String? paymentMethodId,
    int? acceptedFeeInCents,
    List<String>? photoKeys,
    String? notes,
    String? preferredDate,
    String? idempotencyKey,
  }) {
    return customerDataSource.createAddOnOrder(
      addOnId: addOnId,
      paymentMethodId: paymentMethodId,
      acceptedFeeInCents: acceptedFeeInCents,
      photoKeys: photoKeys,
      notes: notes,
      preferredDate: preferredDate,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<CancelAddOnOrderResModel> cancelAddOnOrder({
    required String workOrderId,
    String? idempotencyKey,
  }) {
    return customerDataSource.cancelAddOnOrder(
      workOrderId: workOrderId,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<QuotesResModel> getQuotes() {
    return customerDataSource.getQuotes();
  }

  Future<ApproveQuoteResModel> approveQuote({
    required String quoteId,
    String? idempotencyKey,
  }) {
    return customerDataSource.approveQuote(
      quoteId: quoteId,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<DeclineQuoteResModel> declineQuote({
    required String quoteId,
    String? reason,
    String? idempotencyKey,
  }) {
    return customerDataSource.declineQuote(
      quoteId: quoteId,
      reason: reason,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<CustomerHistoryResModel> getCustomerHistory({String? kind, int limit = 20}) {
    return customerDataSource.getCustomerHistory(kind: kind, limit: limit);
  }

  Future<VisitDetailResModel> getVisitDetail({required String visitId}) {
    return customerDataSource.getVisitDetail(visitId: visitId);
  }

  Future<RateVisitResModel> rateVisit({
    required String visitId,
    required int rating,
    String? feedback,
    String? idempotencyKey,
  }) {
    return customerDataSource.rateVisit(
      visitId: visitId,
      rating: rating,
      feedback: feedback,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<CustomerProfileResModel> getCustomerProfile() => customerDataSource.getCustomerProfile();

  Future<CustomerPlanResModel> getCustomerPlan() => customerDataSource.getCustomerPlan();

  Future<CustomerInvoicesResModel> getCustomerInvoices() => customerDataSource.getCustomerInvoices();

  Future<LogoutResModel> logoutUser({required String refreshToken, String? idempotencyKey}) =>
      customerDataSource.logoutUser(refreshToken: refreshToken, idempotencyKey: idempotencyKey);

  Future<ServiceStatusResModel> getServiceStatus() => customerDataSource.getServiceStatus();

  Future<CustomerLicenceResModel> getCustomerLicence() {
    return customerDataSource.getCustomerLicence();
  }

  Future<TechnicianProfileResModel> getTechnicianProfile({required String id}) {
    return customerDataSource.getTechnicianProfile(id: id);
  }

  Future<SupportReportOptionsResModel> getSupportReportOptions() {
    return customerDataSource.getSupportReportOptions();
  }

  Future<CreateSupportReportResModel> createSupportReport({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) {
    return customerDataSource.createSupportReport(
      body: body,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<SwitchCompanyResModel> switchCompany({
    required String companyId,
    String? idempotencyKey,
  }) {
    return customerDataSource.switchCompany(
      companyId: companyId,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<SupportMessagesResModel> getSupportMessages({int limit = 50, String? before}) =>
      customerDataSource.getSupportMessages(limit: limit, before: before);

  Future<SupportSocketAuthResModel> getSupportSocketAuth() =>
      customerDataSource.getSupportSocketAuth();

  Future<UploadUrlResModel> getChatPhotoUploadUrl({required String clientUuid}) =>
      customerDataSource.getChatPhotoUploadUrl(clientUuid: clientUuid);

  Future<SendMessageResModel> sendSupportMessage({
    required String body,
    required String clientUuid,
    String? attachmentStorageKey,
    String? idempotencyKey,
  }) =>
      customerDataSource.sendSupportMessage(
        body: body,
        clientUuid: clientUuid,
        attachmentStorageKey: attachmentStorageKey,
        idempotencyKey: idempotencyKey,
      );

  Future<MarkSupportReadResModel> markSupportRead() => customerDataSource.markSupportRead();

  Future<CustomerPoolsResModel> getCustomerPools() {
    return customerDataSource.getCustomerPools();
  }
}*/