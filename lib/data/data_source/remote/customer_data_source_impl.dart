import '../../../domain/model/customer_model/add_on_checkout_model.dart';
import '../../../domain/model/customer_model/add_ons_model.dart';
import '../../../domain/model/customer_model/customer_company_model.dart';
import '../../../domain/model/customer_model/customer_history_model.dart';
import '../../../domain/model/customer_model/customer_home_model.dart';
import '../../../domain/model/customer_model/customer_invoices_model.dart';
import '../../../domain/model/customer_model/customer_licence_model.dart';
import '../../../domain/model/customer_model/customer_notification_model.dart';
import '../../../domain/model/customer_model/customer_plan_model.dart';
import '../../../domain/model/customer_model/customer_pools_model.dart';
import '../../../domain/model/customer_model/customer_profile_model.dart';
import '../../../domain/model/customer_model/logout_model.dart';
import '../../../domain/model/customer_model/pool_health_model.dart';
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
import '../../../domain/model/customer_model/water_test_history_model.dart';
import 'add_ons_remote_data_source.dart';
import 'customer_data_source.dart';
import 'dashboard_remote_data_source.dart';
import 'profile_remote_data_source.dart';
import 'quotes_remote_data_source.dart';
import 'support_remote_data_source.dart';
import 'visits_remote_data_source.dart';

class CustomerDataSourceImpl extends CustomerDataSource {
  final DashboardRemoteDataSource _dashboardDS;
  final VisitsRemoteDataSource _visitsDS;
  final QuotesRemoteDataSource _quotesDS;
  final SupportRemoteDataSource _supportDS;
  final ProfileRemoteDataSource _profileDS;
  final AddOnsRemoteDataSource _addOnsDS;

  CustomerDataSourceImpl({
    DashboardRemoteDataSource? dashboardDS,
    VisitsRemoteDataSource? visitsDS,
    QuotesRemoteDataSource? quotesDS,
    SupportRemoteDataSource? supportDS,
    ProfileRemoteDataSource? profileDS,
    AddOnsRemoteDataSource? addOnsDS,
  })  : _dashboardDS = dashboardDS ?? DashboardRemoteDataSourceImpl(),
        _visitsDS = visitsDS ?? VisitsRemoteDataSourceImpl(),
        _quotesDS = quotesDS ?? QuotesRemoteDataSourceImpl(),
        _supportDS = supportDS ?? SupportRemoteDataSourceImpl(),
        _profileDS = profileDS ?? ProfileRemoteDataSourceImpl(),
        _addOnsDS = addOnsDS ?? AddOnsRemoteDataSourceImpl();

  // Dashboard & Pool Health
  @override
  Future<CustomerHomeResModel> getCustomerHome() => _dashboardDS.getCustomerHome();

  @override
  Future<NotificationResModel> getNotifications({int limit = 50}) => _dashboardDS.getNotifications(limit: limit);

  @override
  Future<CustomerCompanyResModel> getCustomerCompanies() => _dashboardDS.getCustomerCompanies();

  @override
  Future<void> markNotificationsRead({String? readThrough, String? notificationId}) =>
      _dashboardDS.markNotificationsRead(readThrough: readThrough, notificationId: notificationId);
  @override
  Future<Map<String, dynamic>> getInvitations() => _dashboardDS.getInvitations();

  @override
  Future<Map<String, dynamic>> acceptInvitation({required String id}) => _dashboardDS.acceptInvitation(id: id);

  @override
  Future<Map<String, dynamic>> declineInvitation({required String id}) => _dashboardDS.declineInvitation(id: id);

  @override
  Future<PoolHealthResModel> getPoolHealth() => _dashboardDS.getPoolHealth();

  @override
  Future<WaterTestHistoryResModel> getWaterTestHistory({int weeks = 8}) => _dashboardDS.getWaterTestHistory(weeks: weeks);

  @override
  Future<CustomerPoolsResModel> getCustomerPools() => _dashboardDS.getCustomerPools();

  // Visits & Services
  @override
  Future<ScheduledVisitsResModel> getScheduledVisits() => _visitsDS.getScheduledVisits();

  @override
  Future<VisitUnavailableResModel> markVisitUnavailable({
    required String visitId,
    required String reason,
    String? note,
    String? idempotencyKey,
  }) =>
      _visitsDS.markVisitUnavailable(visitId: visitId, reason: reason, note: note, idempotencyKey: idempotencyKey);

  @override
  Future<VisitAvailableResModel> markVisitAvailable({required String visitId, String? idempotencyKey}) =>
      _visitsDS.markVisitAvailable(visitId: visitId, idempotencyKey: idempotencyKey);

  @override
  Future<UpcomingVisitResModel> getUpcomingVisitDetail({required String visitId}) =>
      _visitsDS.getUpcomingVisitDetail(visitId: visitId);

  @override
  Future<UpcomingVisitResModel> updateVisitNote({
    required String visitId,
    required String note,
    String? idempotencyKey,
  }) =>
      _visitsDS.updateVisitNote(visitId: visitId, note: note, idempotencyKey: idempotencyKey);

  @override
  Future<CustomerHistoryResModel> getCustomerHistory({String? kind, int limit = 20}) =>
      _visitsDS.getCustomerHistory(kind: kind, limit: limit);

  @override
  Future<VisitDetailResModel> getVisitDetail({required String visitId}) => _visitsDS.getVisitDetail(visitId: visitId);

  @override
  Future<RateVisitResModel> rateVisit({
    required String visitId,
    required int rating,
    String? feedback,
    String? idempotencyKey,
  }) =>
      _visitsDS.rateVisit(visitId: visitId, rating: rating, feedback: feedback, idempotencyKey: idempotencyKey);

  @override
  Future<ServiceRequestOptionsResModel> getServiceRequestOptions() => _visitsDS.getServiceRequestOptions();

  @override
  Future<ServiceRequestResModel> createServiceRequest({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) =>
      _visitsDS.createServiceRequest(body: body, idempotencyKey: idempotencyKey);

  // Quotes
  @override
  Future<QuotesResModel> getQuotes() => _quotesDS.getQuotes();

  @override
  Future<ApproveQuoteResModel> approveQuote({required String quoteId, String? idempotencyKey}) =>
      _quotesDS.approveQuote(quoteId: quoteId, idempotencyKey: idempotencyKey);

  @override
  Future<DeclineQuoteResModel> declineQuote({required String quoteId, String? reason, String? idempotencyKey}) =>
      _quotesDS.declineQuote(quoteId: quoteId, reason: reason, idempotencyKey: idempotencyKey);

  // Support & Reports
  @override
  Future<SupportMessagesResModel> getSupportMessages({int limit = 50, String? before}) =>
      _supportDS.getSupportMessages(limit: limit, before: before);

  @override
  Future<SupportSocketAuthResModel> getSupportSocketAuth() => _supportDS.getSupportSocketAuth();

  @override
  Future<UploadUrlResModel> getChatPhotoUploadUrl({required String clientUuid}) =>
      _supportDS.getChatPhotoUploadUrl(clientUuid: clientUuid);

  @override
  Future<SendMessageResModel> sendSupportMessage({
    required String body,
    required String clientUuid,
    String? attachmentStorageKey,
    String? idempotencyKey,
  }) =>
      _supportDS.sendSupportMessage(
        body: body,
        clientUuid: clientUuid,
        attachmentStorageKey: attachmentStorageKey,
        idempotencyKey: idempotencyKey,
      );

  @override
  Future<MarkSupportReadResModel> markSupportRead() => _supportDS.markSupportRead();

  @override
  Future<SupportReportOptionsResModel> getSupportReportOptions() => _supportDS.getSupportReportOptions();

  @override
  Future<CreateSupportReportResModel> createSupportReport({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) =>
      _supportDS.createSupportReport(body: body, idempotencyKey: idempotencyKey);

  // Profile & Subscriptions
  @override
  Future<CustomerProfileResModel> getCustomerProfile() => _profileDS.getCustomerProfile();

  @override
  Future<CustomerPlanResModel> getCustomerPlan() => _profileDS.getCustomerPlan();

  @override
  Future<CustomerInvoicesResModel> getCustomerInvoices() => _profileDS.getCustomerInvoices();

  @override
  Future<LogoutResModel> logoutUser({required String refreshToken, String? idempotencyKey}) =>
      _profileDS.logoutUser(refreshToken: refreshToken, idempotencyKey: idempotencyKey);

  @override
  Future<ServiceStatusResModel> getServiceStatus() => _profileDS.getServiceStatus();

  @override
  Future<CustomerLicenceResModel> getCustomerLicence() => _profileDS.getCustomerLicence();

  @override
  Future<TechnicianProfileResModel> getTechnicianProfile({required String id}) =>
      _profileDS.getTechnicianProfile(id: id);

  @override
  Future<SwitchCompanyResModel> switchCompany({required String companyId, String? idempotencyKey}) =>
      _profileDS.switchCompany(companyId: companyId, idempotencyKey: idempotencyKey);

  // Add-ons & Uploads
  @override
  Future<AddOnsResModel> getAddOns() => _addOnsDS.getAddOns();

  @override
  Future<AddOnDetailResModel> getAddOnDetail({required String id}) => _addOnsDS.getAddOnDetail(id: id);

  @override
  Future<AddOnQuoteResModel> quoteAddOn({
    required String addOnId,
    String? paymentMethodId,
    String? idempotencyKey,
  }) =>
      _addOnsDS.quoteAddOn(addOnId: addOnId, paymentMethodId: paymentMethodId, idempotencyKey: idempotencyKey);

  @override
  Future<AddOnOrderResModel> createAddOnOrder({
    required String addOnId,
    String? paymentMethodId,
    int? acceptedFeeInCents,
    List<String>? photoKeys,
    String? notes,
    String? preferredDate,
    String? idempotencyKey,
  }) =>
      _addOnsDS.createAddOnOrder(
        addOnId: addOnId,
        paymentMethodId: paymentMethodId,
        acceptedFeeInCents: acceptedFeeInCents,
        photoKeys: photoKeys,
        notes: notes,
        preferredDate: preferredDate,
        idempotencyKey: idempotencyKey,
      );

  @override
  Future<CancelAddOnOrderResModel> cancelAddOnOrder({required String workOrderId, String? idempotencyKey}) =>
      _addOnsDS.cancelAddOnOrder(workOrderId: workOrderId, idempotencyKey: idempotencyKey);

  @override
  Future<UploadUrlResModel> getPhotoUploadUrl({required String clientUuid}) =>
      _addOnsDS.getPhotoUploadUrl(clientUuid: clientUuid);

  @override
  Future<void> uploadPhotoBytes({required String uploadUrl, required List<int> bytes}) =>
      _addOnsDS.uploadPhotoBytes(uploadUrl: uploadUrl, bytes: bytes);
}

/*import 'package:dio/dio.dart';

import '../../../../../../data/api/api_caller.dart';
import '../../../../../../data/api/api_constants.dart' as api_constants;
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
import '../../../domain/model/customer_model/pool_health_model.dart';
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
import '../../../domain/model/customer_model/water_test_history_model.dart';
import 'customer_data_source.dart';

class CustomerDataSourceImpl extends CustomerDataSource with ApiCaller {
  @override
  Future<CustomerHomeResModel> getCustomerHome() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerHome),
    );
    return CustomerHomeResModel.fromJson(data);
  }

  @override
  Future<NotificationResModel> getNotifications({int limit = 50}) async {
    var data = await execute(
      apiCaller.get(
        url: api_constants.customerNotifications,
        queryParams: {'limit': limit},
      ),
    );
    return NotificationResModel.fromJson(data);
  }

  @override
  Future<CustomerCompanyResModel> getCustomerCompanies() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerCompanies),
    );
    return CustomerCompanyResModel.fromJson(data);
  }

  @override
  Future<void> markNotificationsRead() async {
    final key = 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    await execute(
      apiCaller.post(
        url: api_constants.customerNotificationsRead,
        data: {},
        options: options,
      ),
    );
  }

  @override
  Future<Map<String, dynamic>> getInvitations() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerInvitations),
    );
    return data is Map<String, dynamic> ? data : {};
  }

  @override
  Future<Map<String, dynamic>> acceptInvitation({required String id}) async {
    var data = await execute(
      apiCaller.post(
        url: '${api_constants.customerAcceptInvitation}/$id/accept',
        data: {},
      ),
    );
    return data is Map<String, dynamic> ? data : {};
  }

  @override
  Future<Map<String, dynamic>> declineInvitation({required String id}) async {
    var data = await execute(
      apiCaller.post(
        url: '${api_constants.customerDeclineInvitation}/$id/decline',
        data: {},
      ),
    );
    return data is Map<String, dynamic> ? data : {};
  }

  @override
  Future<PoolHealthResModel> getPoolHealth() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerPoolHealth),
    );
    return PoolHealthResModel.fromJson(data);
  }

  @override
  Future<WaterTestHistoryResModel> getWaterTestHistory({int weeks = 8}) async {
    var data = await execute(
      apiCaller.get(
        url: api_constants.customerReadingsHistory,
        queryParams: {'weeks': weeks},
      ),
    );
    return WaterTestHistoryResModel.fromJson(data);
  }

  @override
  Future<ScheduledVisitsResModel> getScheduledVisits() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerScheduledVisits),
    );
    return ScheduledVisitsResModel.fromJson(data);
  }

  @override
  Future<VisitUnavailableResModel> markVisitUnavailable({
    required String visitId,
    required String reason,
    String? note,
    String? idempotencyKey,
  }) async {
    final Map<String, dynamic> body = {
      'reason': reason,
      if (note != null && note.isNotEmpty) 'note': note,
    };

    final key = (idempotencyKey != null && idempotencyKey.isNotEmpty)
        ? idempotencyKey
        : 'key_${DateTime.now().microsecondsSinceEpoch}';

    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(
        url: '${api_constants.customerVisitsBase}/$visitId/unavailable',
        data: body,
        options: options, // <-- Pass options containing Idempotency-Key header
      ),
    );
    return VisitUnavailableResModel.fromJson(data);
  }

  @override
  Future<VisitAvailableResModel> markVisitAvailable({
    required String visitId,
    String? idempotencyKey,
  }) async {
    final key = (idempotencyKey != null && idempotencyKey.isNotEmpty)
        ? idempotencyKey
        : 'key_${DateTime.now().microsecondsSinceEpoch}';

    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(
        url: '${api_constants.customerVisitsBase}/$visitId/available',
        data: {},
        options: options, // <-- Pass options containing Idempotency-Key header
      ),
    );
    return VisitAvailableResModel.fromJson(data);
  }

  @override
  Future<UpcomingVisitResModel> getUpcomingVisitDetail({required String visitId}) async {
    var data = await execute(
      apiCaller.get(url: '${api_constants.customerScheduledVisits}/$visitId'),
    );
    return UpcomingVisitResModel.fromJson(data);
  }

  @override
  Future<UpcomingVisitResModel> updateVisitNote({
    required String visitId,
    required String note,
    String? idempotencyKey,
  }) async {
    final options = idempotencyKey != null && idempotencyKey.isNotEmpty
        ? Options(headers: {'Idempotency-Key': idempotencyKey})
        : null;

    var data = await execute(
      apiCaller.put(
        url: '${api_constants.customerScheduledVisits}/$visitId/note',
        data: {'note': note},
        options: options,
      ),
    );
    return UpcomingVisitResModel.fromJson(data);
  }

  @override
  Future<ServiceRequestResModel> createServiceRequest({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) async {
    final options = idempotencyKey != null && idempotencyKey.isNotEmpty
        ? Options(headers: {'Idempotency-Key': idempotencyKey})
        : null;

    var data = await execute(
      apiCaller.post(
        url: api_constants.customerServiceRequests,
        data: body,
        options: options,
      ),
    );
    return ServiceRequestResModel.fromJson(data);
  }

  @override
  Future<ServiceRequestOptionsResModel> getServiceRequestOptions() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerServiceRequests),
    );
    return ServiceRequestOptionsResModel.fromJson(data);
  }

  @override
  Future<UploadUrlResModel> getPhotoUploadUrl({required String clientUuid}) async {
    final key = 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(
        url: '/api/mob/customer/uploads',
        data: {
          'purpose': 'request_photo',
          'mimeType': 'image/jpeg',
          'clientUuid': clientUuid,
        },
        options: options,
      ),
    );
    return UploadUrlResModel.fromJson(data);
  }

  @override
  Future<void> uploadPhotoBytes({required String uploadUrl, required List<int> bytes}) async {
    // Signed PUT upload without Authorization header
    await Dio().put(
      uploadUrl,
      data: bytes,
      options: Options(headers: {'Content-Type': 'image/jpeg'}),
    );
  }

  @override
  Future<AddOnsResModel> getAddOns() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerAddOns),
    );
    return AddOnsResModel.fromJson(data);
  }

  @override
  Future<AddOnDetailResModel> getAddOnDetail({required String id}) async {
    var data = await execute(
      apiCaller.get(url: '${api_constants.customerAddOns}/$id'),
    );
    return AddOnDetailResModel.fromJson(data);
  }

  @override
  Future<AddOnQuoteResModel> quoteAddOn({
    required String addOnId,
    String? paymentMethodId,
    String? idempotencyKey,
  }) async {
    final key = idempotencyKey ?? 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    final Map<String, dynamic> body = {};
    if (paymentMethodId != null && paymentMethodId.isNotEmpty) {
      body['paymentMethodId'] = paymentMethodId;
    }

    var data = await execute(
      apiCaller.post(
        url: '${api_constants.customerAddOns}/$addOnId/quote',
        data: body,
        options: options,
      ),
    );
    return AddOnQuoteResModel.fromJson(data);
  }

  @override
  Future<AddOnOrderResModel> createAddOnOrder({
    required String addOnId,
    String? paymentMethodId,
    int? acceptedFeeInCents,
    List<String>? photoKeys,
    String? notes,
    String? preferredDate,
    String? idempotencyKey,
  }) async {
    final key = idempotencyKey ?? 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    final Map<String, dynamic> body = {
      if (acceptedFeeInCents != null) 'acceptedFeeInCents': acceptedFeeInCents,
      if (paymentMethodId != null && paymentMethodId.isNotEmpty)
        'payment': {'paymentMethodId': paymentMethodId},
      if (preferredDate != null && preferredDate.isNotEmpty)
        'preferredDate': preferredDate,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
      if (photoKeys != null && photoKeys.isNotEmpty) 'photoKeys': photoKeys,
    };

    var data = await execute(
      apiCaller.post(
        url: '${api_constants.customerAddOns}/$addOnId/order',
        data: body,
        options: options,
      ),
    );
    return AddOnOrderResModel.fromJson(data);
  }

  @override
  Future<CancelAddOnOrderResModel> cancelAddOnOrder({
    required String workOrderId,
    String? idempotencyKey,
  }) async {
    final key = idempotencyKey ?? 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(
        url: '${api_constants.customerAddOnOrders}/$workOrderId/cancel',
        data: {},
        options: options,
      ),
    );
    return CancelAddOnOrderResModel.fromJson(data);
  }

  @override
  Future<QuotesResModel> getQuotes() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerQuotes),
    );
    return QuotesResModel.fromJson(data);
  }

  @override
  Future<ApproveQuoteResModel> approveQuote({
    required String quoteId,
    String? idempotencyKey,
  }) async {
    final key = idempotencyKey ?? 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(
        url: '${api_constants.customerQuotes}/$quoteId/approve',
        data: {},
        options: options,
      ),
    );
    return ApproveQuoteResModel.fromJson(data);
  }

  @override
  Future<DeclineQuoteResModel> declineQuote({
    required String quoteId,
    String? reason,
    String? idempotencyKey,
  }) async {
    final key = idempotencyKey ?? 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    final Map<String, dynamic> body = {
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    };

    var data = await execute(
      apiCaller.post(
        url: '${api_constants.customerQuotes}/$quoteId/decline',
        data: body,
        options: options,
      ),
    );
    return DeclineQuoteResModel.fromJson(data);
  }

  @override
  Future<CustomerHistoryResModel> getCustomerHistory({String? kind, int limit = 20}) async {
    final queryParams = <String, dynamic>{
      'limit': limit,
      if (kind != null && kind.isNotEmpty) 'kind': kind,
    };
    var data = await execute(
      apiCaller.get(
        url: api_constants.customerHistory,
        queryParams: queryParams,
      ),
    );
    return CustomerHistoryResModel.fromJson(data);
  }

  @override
  Future<VisitDetailResModel> getVisitDetail({required String visitId}) async {
    var data = await execute(
      apiCaller.get(url: '${api_constants.customerVisitsBase}/$visitId'),
    );
    return VisitDetailResModel.fromJson(data);
  }

  @override
  Future<RateVisitResModel> rateVisit({
    required String visitId,
    required int rating,
    String? feedback,
    String? idempotencyKey,
  }) async {
    final key = idempotencyKey ?? 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    final Map<String, dynamic> body = {
      'rating': rating,
      if (feedback != null && feedback.isNotEmpty) 'feedback': feedback,
    };

    var data = await execute(
      apiCaller.post(
        url: '${api_constants.customerVisitsBase}/$visitId/rate',
        data: body,
        options: options,
      ),
    );
    return RateVisitResModel.fromJson(data);
  }

  @override
  Future<CustomerProfileResModel> getCustomerProfile() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerProfile),
    );
    return CustomerProfileResModel.fromJson(data);
  }

  @override
  Future<CustomerPlanResModel> getCustomerPlan() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerPlan),
    );
    return CustomerPlanResModel.fromJson(data);
  }

  @override
  Future<CustomerInvoicesResModel> getCustomerInvoices() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerInvoices),
    );
    return CustomerInvoicesResModel.fromJson(data);
  }

  @override
  Future<LogoutResModel> logoutUser({required String refreshToken, String? idempotencyKey}) async {
    final key = idempotencyKey ?? 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(
        url: api_constants.logout,
        data: {'refreshToken': refreshToken},
        options: options,
      ),
    );
    return LogoutResModel.fromJson(data);
  }

  @override
  Future<ServiceStatusResModel> getServiceStatus() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerServiceStatus),
    );
    return ServiceStatusResModel.fromJson(data);
  }

  @override
  Future<CustomerLicenceResModel> getCustomerLicence() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerLicence),
    );
    return CustomerLicenceResModel.fromJson(data);
  }

  @override
  Future<TechnicianProfileResModel> getTechnicianProfile({required String id}) async {
    var data = await execute(
      apiCaller.get(url: '${api_constants.customerTechnician}/$id'),
    );
    return TechnicianProfileResModel.fromJson(data);
  }

  @override
  Future<SupportReportOptionsResModel> getSupportReportOptions() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerSupportReports),
    );
    return SupportReportOptionsResModel.fromJson(data);
  }

  @override
  Future<CreateSupportReportResModel> createSupportReport({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) async {
    final key = idempotencyKey ?? 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(
        url: api_constants.customerSupportReports,
        data: body,
        options: options,
      ),
    );
    return CreateSupportReportResModel.fromJson(data);
  }

  @override
  Future<SwitchCompanyResModel> switchCompany({
    required String companyId,
    String? idempotencyKey,
  }) async {
    final key = idempotencyKey ?? 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(
        url: api_constants.customerSwitchCompany,
        data: {'companyId': companyId},
        options: options,
      ),
    );
    return SwitchCompanyResModel.fromJson(data);
  }

  @override
  Future<SupportMessagesResModel> getSupportMessages({
    int limit = 50,
    String? before,
  }) async {
    final queryParams = <String, dynamic>{
      'limit': limit,
      if (before != null && before.isNotEmpty) 'before': before,
    };
    var data = await execute(
      apiCaller.get(
        url: api_constants.customerSupportMessages,
        queryParams: queryParams,
      ),
    );
    return SupportMessagesResModel.fromJson(data);
  }

  @override
  Future<SupportSocketAuthResModel> getSupportSocketAuth() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerSupportSocketAuth),
    );
    return SupportSocketAuthResModel.fromJson(data);
  }

  @override
  Future<UploadUrlResModel> getChatPhotoUploadUrl({required String clientUuid}) async {
    final key = 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(
        url: '/api/mob/customer/uploads',
        data: {
          'purpose': 'chat_photo',
          'mimeType': 'image/jpeg',
          'clientUuid': clientUuid,
        },
        options: options,
      ),
    );
    return UploadUrlResModel.fromJson(data);
  }

  @override
  Future<SendMessageResModel> sendSupportMessage({
    required String body,
    required String clientUuid,
    String? attachmentStorageKey,
    String? idempotencyKey,
  }) async {
    final key = idempotencyKey ?? 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    final payload = <String, dynamic>{
      'body': body,
      'clientUuid': clientUuid,
      if (attachmentStorageKey != null && attachmentStorageKey.isNotEmpty)
        'attachmentStorageKey': attachmentStorageKey,
    };

    var data = await execute(
      apiCaller.post(
        url: api_constants.customerSupportMessages,
        data: payload,
        options: options,
      ),
    );
    return SendMessageResModel.fromJson(data);
  }

  @override
  Future<MarkSupportReadResModel> markSupportRead() async {
    final key = 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(
        url: api_constants.customerSupportRead,
        data: {},
        options: options,
      ),
    );
    return MarkSupportReadResModel.fromJson(data);
  }

  @override
  Future<CustomerPoolsResModel> getCustomerPools() async {
    var data = await execute(
      apiCaller.get(url: api_constants.customerPools),
    );
    return CustomerPoolsResModel.fromJson(data);
  }
}*/