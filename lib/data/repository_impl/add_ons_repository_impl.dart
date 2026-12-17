import 'package:dio/dio.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../domain/model/customer_model/add_on_checkout_model.dart';
import '../../../domain/model/customer_model/add_ons_model.dart';
import '../../../domain/repo/customer_repo/add_ons_repo.dart';
import '../data_source/remote/add_ons_remote_data_source.dart';

class AddOnsRepositoryImpl implements AddOnsRepo {
  final AddOnsRemoteDataSource remoteDataSource;

  AddOnsRepositoryImpl(this.remoteDataSource);

  @override
  Future<Result<AddOnsResModel>> getAddOns() => _safeCall(remoteDataSource.getAddOns);

  @override
  Future<Result<AddOnDetailResModel>> getAddOnDetail({required String id}) =>
      _safeCall(() => remoteDataSource.getAddOnDetail(id: id));

  @override
  Future<Result<AddOnQuoteResModel>> quoteAddOn({required String addOnId, String? paymentMethodId, String? idempotencyKey}) =>
      _safeCall(() => remoteDataSource.quoteAddOn(addOnId: addOnId, paymentMethodId: paymentMethodId, idempotencyKey: idempotencyKey));

  @override
  Future<Result<AddOnOrderResModel>> createAddOnOrder({
    required String addOnId,
    String? paymentMethodId,
    int? acceptedFeeInCents,
    List<String>? photoKeys,
    String? notes,
    String? preferredDate,
    String? idempotencyKey,
  }) async {
    try {
      final res = await remoteDataSource.createAddOnOrder(
        addOnId: addOnId,
        paymentMethodId: paymentMethodId,
        acceptedFeeInCents: acceptedFeeInCents,
        photoKeys: photoKeys,
        notes: notes,
        preferredDate: preferredDate,
        idempotencyKey: idempotencyKey,
      );
      return Success(res);
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        return const FailureResult(FeeChangedFailure("The fee has changed. Please review the updated total."));
      } else if (e.response?.statusCode == 429) {
        final retrySecs = e.response?.data?['details']?['retryAfterSeconds'] as int? ?? 60;
        return FailureResult(RateLimitFailure("Too many attempts.", retryAfterSeconds: retrySecs));
      }
      return FailureResult(_mapDioException(e));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Result<CancelAddOnOrderResModel>> cancelAddOnOrder({required String workOrderId, String? idempotencyKey}) =>
      _safeCall(() => remoteDataSource.cancelAddOnOrder(workOrderId: workOrderId, idempotencyKey: idempotencyKey));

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