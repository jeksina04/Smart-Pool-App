import 'package:dio/dio.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../domain/entity/scheduled_visit.dart';
import '../../../domain/model/customer_model/customer_history_model.dart';
import '../../../domain/model/customer_model/rate_visit_model.dart';
import '../../../domain/model/customer_model/scheduled_visits_model.dart';
import '../../../domain/model/customer_model/technician_profile_model.dart';
import '../../../domain/model/customer_model/upcoming_visit_model.dart';
import '../../../domain/model/customer_model/visit_detail_model.dart';
import '../../../domain/repo/customer_repo/visits_repo.dart';
import '../data_source/remote/visits_remote_data_source.dart';
import '../data_source/remote/profile_remote_data_source.dart';
import '../mapper/scheduled_visits_mapper.dart';

class VisitsRepositoryImpl implements VisitsRepo {
  final VisitsRemoteDataSource visitsDS;
  final ProfileRemoteDataSource profileDS;

  VisitsRepositoryImpl({
    required this.visitsDS,
    required this.profileDS,
  });

  @override
  Future<Result<ScheduledVisitsResModel>> getScheduledVisits() => _safeCall(visitsDS.getScheduledVisits);

  @override
  Future<Result<VisitUnavailableResModel>> markVisitUnavailable({
    required String visitId,
    required String reason,
    String? note,
    String? idempotencyKey,
  }) => _safeCall(() => visitsDS.markVisitUnavailable(visitId: visitId, reason: reason, note: note, idempotencyKey: idempotencyKey));

  @override
  Future<Result<VisitAvailableResModel>> markVisitAvailable({required String visitId, String? idempotencyKey}) =>
      _safeCall(() => visitsDS.markVisitAvailable(visitId: visitId, idempotencyKey: idempotencyKey));

  @override
  Future<Result<UpcomingVisitResModel>> getUpcomingVisitDetail({required String visitId}) =>
      _safeCall(() => visitsDS.getUpcomingVisitDetail(visitId: visitId));

  @override
  Future<Result<UpcomingVisitResModel>> updateVisitNote({required String visitId, required String note, String? idempotencyKey}) =>
      _safeCall(() => visitsDS.updateVisitNote(visitId: visitId, note: note, idempotencyKey: idempotencyKey));

  @override
  Future<Result<VisitDetailResModel>> getVisitDetail({required String visitId}) =>
      _safeCall(() => visitsDS.getVisitDetail(visitId: visitId));

  @override
  Future<Result<RateVisitResModel>> rateVisit({required String visitId, required int rating, String? feedback, String? idempotencyKey}) =>
      _safeCall(() => visitsDS.rateVisit(visitId: visitId, rating: rating, feedback: feedback, idempotencyKey: idempotencyKey));

  @override
  Future<Result<TechnicianProfileResModel>> getTechnicianProfile({required String id}) =>
      _safeCall(() => profileDS.getTechnicianProfile(id: id));

  @override
  Future<Result<CustomerHistoryResModel>> getCustomerHistory({String? kind, int limit = 20}) =>
      _safeCall(() => visitsDS.getCustomerHistory(kind: kind, limit: limit));

  @override
  Future<Result<ScheduledVisitsEntity>> getScheduledVisitsData() async {
    try {
      final dto = await visitsDS.getScheduledVisits();
      if (dto.data == null) return const FailureResult(ServerFailure("No scheduled visits data."));
      return Success(dto.data!.toDomain());
    } on DioException catch (e) {
      return FailureResult(_mapDioException(e));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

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