import 'package:dio/dio.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../domain/model/customer_model/quote_model.dart';
import '../../../domain/repo/customer_repo/quotes_repo.dart';
import '../data_source/remote/quotes_remote_data_source.dart';

class QuotesRepositoryImpl implements QuotesRepo {
  final QuotesRemoteDataSource remoteDataSource;

  QuotesRepositoryImpl(this.remoteDataSource);

  @override
  Future<Result<QuotesResModel>> getQuotes() => _safeCall(remoteDataSource.getQuotes);

  @override
  Future<Result<ApproveQuoteResModel>> approveQuote({required String quoteId, String? idempotencyKey}) =>
      _safeCall(() => remoteDataSource.approveQuote(quoteId: quoteId, idempotencyKey: idempotencyKey));

  @override
  Future<Result<DeclineQuoteResModel>> declineQuote({required String quoteId, String? reason, String? idempotencyKey}) =>
      _safeCall(() => remoteDataSource.declineQuote(quoteId: quoteId, reason: reason, idempotencyKey: idempotencyKey));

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