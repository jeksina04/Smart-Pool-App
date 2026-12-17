import '../../../core/error/result.dart';
import '../../entity/scheduled_visit.dart';
import '../../model/customer_model/rate_visit_model.dart';
import '../../model/customer_model/scheduled_visits_model.dart';
import '../../model/customer_model/technician_profile_model.dart';
import '../../model/customer_model/upcoming_visit_model.dart';
import '../../model/customer_model/visit_detail_model.dart';

abstract class VisitsRepo {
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

  Future<Result<VisitDetailResModel>> getVisitDetail({
    required String visitId,
  });

  Future<Result<RateVisitResModel>> rateVisit({
    required String visitId,
    required int rating,
    String? feedback,
    String? idempotencyKey,
  });

  Future<Result<TechnicianProfileResModel>> getTechnicianProfile({
    required String id,
  });

  Future<Result<ScheduledVisitsEntity>> getScheduledVisitsData();
}