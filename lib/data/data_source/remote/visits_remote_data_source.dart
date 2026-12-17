import 'package:dio/dio.dart';
import '../../../../data/api/api_caller.dart';
import '../../../../data/api/api_constants.dart' as api_constants;
import '../../../domain/model/customer_model/customer_history_model.dart';
import '../../../domain/model/customer_model/rate_visit_model.dart';
import '../../../domain/model/customer_model/scheduled_visits_model.dart';
import '../../../domain/model/customer_model/service_request_model.dart';
import '../../../domain/model/customer_model/upcoming_visit_model.dart';
import '../../../domain/model/customer_model/visit_detail_model.dart';

abstract class VisitsRemoteDataSource {
  Future<ScheduledVisitsResModel> getScheduledVisits();
  Future<VisitUnavailableResModel> markVisitUnavailable({
    required String visitId,
    required String reason,
    String? note,
    String? idempotencyKey,
  });
  Future<VisitAvailableResModel> markVisitAvailable({required String visitId, String? idempotencyKey});
  Future<UpcomingVisitResModel> getUpcomingVisitDetail({required String visitId});
  Future<UpcomingVisitResModel> updateVisitNote({
    required String visitId,
    required String note,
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
  Future<ServiceRequestOptionsResModel> getServiceRequestOptions();
  Future<ServiceRequestResModel> createServiceRequest({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  });
}

class VisitsRemoteDataSourceImpl with ApiCaller implements VisitsRemoteDataSource {
  @override
  Future<ScheduledVisitsResModel> getScheduledVisits() async {
    var data = await execute(apiCaller.get(url: api_constants.customerScheduledVisits));
    return ScheduledVisitsResModel.fromJson(data);
  }

  @override
  Future<VisitUnavailableResModel> markVisitUnavailable({
    required String visitId,
    required String reason,
    String? note,
    String? idempotencyKey,
  }) async {
    final body = {'reason': reason, if (note != null && note.isNotEmpty) 'note': note};
    final key = (idempotencyKey != null && idempotencyKey.isNotEmpty)
        ? idempotencyKey
        : 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(url: '${api_constants.customerVisitsBase}/$visitId/unavailable', data: body, options: options),
    );
    return VisitUnavailableResModel.fromJson(data);
  }

  @override
  Future<VisitAvailableResModel> markVisitAvailable({required String visitId, String? idempotencyKey}) async {
    final key = (idempotencyKey != null && idempotencyKey.isNotEmpty)
        ? idempotencyKey
        : 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(url: '${api_constants.customerVisitsBase}/$visitId/available', data: {}, options: options),
    );
    return VisitAvailableResModel.fromJson(data);
  }

  @override
  Future<UpcomingVisitResModel> getUpcomingVisitDetail({required String visitId}) async {
    var data = await execute(apiCaller.get(url: '${api_constants.customerScheduledVisits}/$visitId'));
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
      apiCaller.put(url: '${api_constants.customerScheduledVisits}/$visitId/note', data: {'note': note}, options: options),
    );
    return UpcomingVisitResModel.fromJson(data);
  }

  @override
  Future<CustomerHistoryResModel> getCustomerHistory({String? kind, int limit = 20}) async {
    final queryParams = {'limit': limit, if (kind != null && kind.isNotEmpty) 'kind': kind};
    var data = await execute(apiCaller.get(url: api_constants.customerHistory, queryParams: queryParams));
    return CustomerHistoryResModel.fromJson(data);
  }

  @override
  Future<VisitDetailResModel> getVisitDetail({required String visitId}) async {
    var data = await execute(apiCaller.get(url: '${api_constants.customerVisitsBase}/$visitId'));
    return VisitDetailResModel.fromJson(data);
  }

  @override
  Future<RateVisitResModel> rateVisit({
    required String visitId,
    required int rating,
    String? feedback,
    String? idempotencyKey,
  }) async {
    final body = {'rating': rating, if (feedback != null && feedback.isNotEmpty) 'feedback': feedback};
    final key = (idempotencyKey != null && idempotencyKey.isNotEmpty)
        ? idempotencyKey
        : 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(url: '${api_constants.customerVisitsBase}/$visitId/rate', data: body, options: options),
    );
    return RateVisitResModel.fromJson(data);
  }

  @override
  Future<ServiceRequestOptionsResModel> getServiceRequestOptions() async {
    var data = await execute(apiCaller.get(url: api_constants.customerServiceRequests));
    return ServiceRequestOptionsResModel.fromJson(data);
  }

  @override
  Future<ServiceRequestResModel> createServiceRequest({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) async {
    final options = idempotencyKey != null && idempotencyKey.isNotEmpty
        ? Options(headers: {'Idempotency-Key': idempotencyKey})
        : null;
    var data = await execute(apiCaller.post(url: api_constants.customerServiceRequests, data: body, options: options));
    return ServiceRequestResModel.fromJson(data);
  }
}