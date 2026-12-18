import '../../core/error/result.dart';
import '../../domain/entity/customer_profile.dart';
import '../../domain/entity/pool_health.dart';
import '../../domain/entity/scheduled_visit.dart';
import '../../domain/model/customer_model/add_on_checkout_model.dart';
import '../../domain/model/customer_model/add_ons_model.dart';
import '../../domain/model/customer_model/customer_company_model.dart';
import '../../domain/model/customer_model/customer_history_model.dart';
import '../../domain/model/customer_model/customer_home_model.dart';
import '../../domain/model/customer_model/customer_invoices_model.dart';
import '../../domain/model/customer_model/customer_licence_model.dart';
import '../../domain/model/customer_model/customer_notification_model.dart';
import '../../domain/model/customer_model/customer_plan_model.dart';
import '../../domain/model/customer_model/customer_pools_model.dart';
import '../../domain/model/customer_model/customer_profile_model.dart';
import '../../domain/model/customer_model/delete_account_model.dart';
import '../../domain/model/customer_model/help_and_support_model.dart';
import '../../domain/model/customer_model/customer_legal_documents_model.dart';
import '../../domain/model/customer_model/logout_model.dart';
import '../../domain/model/customer_model/pool_health_model.dart';
import '../../domain/model/customer_model/quote_model.dart';
import '../../domain/model/customer_model/rate_visit_model.dart';
import '../../domain/model/customer_model/scheduled_visits_model.dart';
import '../../domain/model/customer_model/service_request_model.dart';
import '../../domain/model/customer_model/service_status_model.dart';
import '../../domain/model/customer_model/support_chat_model.dart';
import '../../domain/model/customer_model/support_report_model.dart';
import '../../domain/model/customer_model/switch_company_model.dart';
import '../../domain/model/customer_model/technician_profile_model.dart';
import '../../domain/model/customer_model/upcoming_visit_model.dart';
import '../../domain/model/customer_model/visit_detail_model.dart';
import '../../domain/model/customer_model/water_test_history_model.dart';

import '../../domain/repo/customer_repo/customer_repo.dart';
import '../../domain/repo/customer_repo/dashboard_repo.dart';
import '../../domain/repo/customer_repo/pool_health_repo.dart';
import '../../domain/repo/customer_repo/visits_repo.dart';
import '../../domain/repo/customer_repo/service_requests_repo.dart';
import '../../domain/repo/customer_repo/add_ons_repo.dart';
import '../../domain/repo/customer_repo/quotes_repo.dart';
import '../../domain/repo/customer_repo/support_repo.dart';
import '../../domain/repo/customer_repo/profile_repo.dart';
import '../../domain/repo/customer_repo/legal_repo.dart';

class CustomerRepoAdapter implements CustomerRepo {
  final DashboardRepo dashboardRepo;
  final PoolHealthRepo poolHealthRepo;
  final VisitsRepo visitsRepo;
  final ServiceRequestsRepo serviceRequestsRepo;
  final AddOnsRepo addOnsRepo;
  final QuotesRepo quotesRepo;
  final SupportRepo supportRepo;
  final ProfileRepo profileRepo;
  final LegalRepo legalRepo;

  CustomerRepoAdapter({
    required this.dashboardRepo,
    required this.poolHealthRepo,
    required this.visitsRepo,
    required this.serviceRequestsRepo,
    required this.addOnsRepo,
    required this.quotesRepo,
    required this.supportRepo,
    required this.profileRepo,
    required this.legalRepo,
  });

  // Dashboard
  @override
  Future<Result<CustomerHomeResModel>> getCustomerHome() => dashboardRepo.getCustomerHome();
  @override
  Future<Result<NotificationResModel>> getNotifications({int limit = 50}) => dashboardRepo.getNotifications(limit: limit);
  @override
  Future<Result<CustomerCompanyResModel>> getCustomerCompanies() => dashboardRepo.getCustomerCompanies();
  @override
  Future<Result<void>> markNotificationsRead({String? readThrough, String? notificationId}) => dashboardRepo.markNotificationsRead(readThrough: readThrough, notificationId: notificationId);
  @override
  Future<Result<Map<String, dynamic>>> getInvitations() => dashboardRepo.getInvitations();
  @override
  Future<Result<Map<String, dynamic>>> acceptInvitation({required String id}) => dashboardRepo.acceptInvitation(id: id);
  @override
  Future<Result<Map<String, dynamic>>> declineInvitation({required String id}) => dashboardRepo.declineInvitation(id: id);
  @override
  Future<Result<ServiceStatusResModel>> getServiceStatus() => dashboardRepo.getServiceStatus();
  @override
  Future<Result<SwitchCompanyResModel>> switchCompany({required String companyId, String? idempotencyKey}) => dashboardRepo.switchCompany(companyId: companyId, idempotencyKey: idempotencyKey);

  // Pool Health
  @override
  Future<Result<PoolHealthResModel>> getPoolHealth() => poolHealthRepo.getPoolHealth();
  @override
  Future<Result<WaterTestHistoryResModel>> getWaterTestHistory({int weeks = 8}) => poolHealthRepo.getWaterTestHistory(weeks: weeks);
  @override
  Future<Result<CustomerPoolsResModel>> getCustomerPools() => poolHealthRepo.getCustomerPools();
  @override
  Future<Result<PoolHealthEntity>> getPoolHealthData() => poolHealthRepo.getPoolHealthData();

  // Visits
  @override
  Future<Result<ScheduledVisitsResModel>> getScheduledVisits() => visitsRepo.getScheduledVisits();
  @override
  Future<Result<VisitUnavailableResModel>> markVisitUnavailable({required String visitId, required String reason, String? note, String? idempotencyKey}) => visitsRepo.markVisitUnavailable(visitId: visitId, reason: reason, note: note, idempotencyKey: idempotencyKey);
  @override
  Future<Result<VisitAvailableResModel>> markVisitAvailable({required String visitId, String? idempotencyKey}) => visitsRepo.markVisitAvailable(visitId: visitId, idempotencyKey: idempotencyKey);
  @override
  Future<Result<UpcomingVisitResModel>> getUpcomingVisitDetail({required String visitId}) => visitsRepo.getUpcomingVisitDetail(visitId: visitId);
  @override
  Future<Result<UpcomingVisitResModel>> updateVisitNote({required String visitId, required String note, String? idempotencyKey}) => visitsRepo.updateVisitNote(visitId: visitId, note: note, idempotencyKey: idempotencyKey);
  @override
  Future<Result<VisitDetailResModel>> getVisitDetail({required String visitId}) => visitsRepo.getVisitDetail(visitId: visitId);
  @override
  Future<Result<RateVisitResModel>> rateVisit({required String visitId, required int rating, String? feedback, String? idempotencyKey}) => visitsRepo.rateVisit(visitId: visitId, rating: rating, feedback: feedback, idempotencyKey: idempotencyKey);
  @override
  Future<Result<TechnicianProfileResModel>> getTechnicianProfile({required String id}) => visitsRepo.getTechnicianProfile(id: id);
  @override
  Future<Result<ScheduledVisitsEntity>> getScheduledVisitsData() => visitsRepo.getScheduledVisitsData();

  // Service Requests
  @override
  Future<Result<ServiceRequestResModel>> createServiceRequest({required Map<String, dynamic> body, String? idempotencyKey}) => serviceRequestsRepo.createServiceRequest(body: body, idempotencyKey: idempotencyKey);
  @override
  Future<Result<ServiceRequestOptionsResModel>> getServiceRequestOptions() => serviceRequestsRepo.getServiceRequestOptions();
  @override
  Future<Result<UploadUrlResModel>> getPhotoUploadUrl({required String clientUuid}) => serviceRequestsRepo.getPhotoUploadUrl(clientUuid: clientUuid);
  @override
  Future<Result<void>> uploadPhotoBytes({required String uploadUrl, required List<int> bytes}) => serviceRequestsRepo.uploadPhotoBytes(uploadUrl: uploadUrl, bytes: bytes);

  // Add-ons
  @override
  Future<Result<AddOnsResModel>> getAddOns() => addOnsRepo.getAddOns();
  @override
  Future<Result<AddOnDetailResModel>> getAddOnDetail({required String id}) => addOnsRepo.getAddOnDetail(id: id);
  @override
  Future<Result<AddOnQuoteResModel>> quoteAddOn({required String addOnId, String? paymentMethodId, String? idempotencyKey}) => addOnsRepo.quoteAddOn(addOnId: addOnId, paymentMethodId: paymentMethodId, idempotencyKey: idempotencyKey);
  @override
  Future<Result<AddOnOrderResModel>> createAddOnOrder({required String addOnId, String? paymentMethodId, int? acceptedFeeInCents, List<String>? photoKeys, String? notes, String? preferredDate, String? idempotencyKey}) => addOnsRepo.createAddOnOrder(addOnId: addOnId, paymentMethodId: paymentMethodId, acceptedFeeInCents: acceptedFeeInCents, photoKeys: photoKeys, notes: notes, preferredDate: preferredDate, idempotencyKey: idempotencyKey);
  @override
  Future<Result<CancelAddOnOrderResModel>> cancelAddOnOrder({required String workOrderId, String? idempotencyKey}) => addOnsRepo.cancelAddOnOrder(workOrderId: workOrderId, idempotencyKey: idempotencyKey);

  // Quotes
  @override
  Future<Result<QuotesResModel>> getQuotes() => quotesRepo.getQuotes();
  @override
  Future<Result<ApproveQuoteResModel>> approveQuote({required String quoteId, String? idempotencyKey}) => quotesRepo.approveQuote(quoteId: quoteId, idempotencyKey: idempotencyKey);
  @override
  Future<Result<DeclineQuoteResModel>> declineQuote({required String quoteId, String? reason, String? idempotencyKey}) => quotesRepo.declineQuote(quoteId: quoteId, reason: reason, idempotencyKey: idempotencyKey);

  // Support
  @override
  Future<Result<SupportMessagesResModel>> getSupportMessages({int limit = 50, String? before}) => supportRepo.getSupportMessages(limit: limit, before: before);
  @override
  Future<Result<SupportSocketAuthResModel>> getSupportSocketAuth() => supportRepo.getSupportSocketAuth();
  @override
  Future<Result<UploadUrlResModel>> getChatPhotoUploadUrl({required String clientUuid}) => supportRepo.getChatPhotoUploadUrl(clientUuid: clientUuid);
  @override
  Future<Result<SendMessageResModel>> sendSupportMessage({required String body, required String clientUuid, String? attachmentStorageKey, String? idempotencyKey}) => supportRepo.sendSupportMessage(body: body, clientUuid: clientUuid, attachmentStorageKey: attachmentStorageKey, idempotencyKey: idempotencyKey);
  @override
  Future<Result<MarkSupportReadResModel>> markSupportRead() => supportRepo.markSupportRead();
  @override
  Future<Result<SupportReportOptionsResModel>> getSupportReportOptions() => supportRepo.getSupportReportOptions();
  @override
  Future<Result<CreateSupportReportResModel>> createSupportReport({required Map<String, dynamic> body, String? idempotencyKey}) => supportRepo.createSupportReport(body: body, idempotencyKey: idempotencyKey);
  @override
  Future<Result<HelpAndSupportResModel>> getHelpAndSupport() => supportRepo.getHelpAndSupport();

  // Profile
  @override
  Future<Result<CustomerProfileResModel>> getCustomerProfile() => profileRepo.getCustomerProfile();
  @override
  Future<Result<CustomerPlanResModel>> getCustomerPlan() => profileRepo.getCustomerPlan();
  @override
  Future<Result<CustomerInvoicesResModel>> getCustomerInvoices() => profileRepo.getCustomerInvoices();
  @override
  Future<Result<CustomerLicenceResModel>> getCustomerLicence() => profileRepo.getCustomerLicence();
  @override
  Future<Result<CustomerHistoryResModel>> getCustomerHistory({String? kind, int limit = 20}) => profileRepo.getCustomerHistory(kind: kind, limit: limit);
  @override
  Future<Result<LogoutResModel>> logoutUser({required String refreshToken, String? idempotencyKey}) => profileRepo.logoutUser(refreshToken: refreshToken, idempotencyKey: idempotencyKey);
  @override
  Future<Result<DeleteAccountResModel>> deleteAccount({required String idempotencyKey}) => profileRepo.deleteAccount(idempotencyKey: idempotencyKey);
  @override
  Future<Result<CustomerProfileEntity>> getCustomerProfileData() => profileRepo.getCustomerProfileData();

  // Legal
  @override
  Future<Result<CustomerLegalDocumentsResModel>> getLegalDocuments() => legalRepo.getLegalDocuments();
  @override
  Future<Result<CustomerLegalDocumentResModel>> getLegalDocument({required String id}) => legalRepo.getLegalDocument(id: id);
}