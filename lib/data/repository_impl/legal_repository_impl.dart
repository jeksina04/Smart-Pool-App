import 'package:dio/dio.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/model/customer_model/customer_legal_documents_model.dart';
import '../../../domain/repo/customer_repo/legal_repo.dart';
import '../data_source/remote/profile_remote_data_source.dart';

class LegalRepositoryImpl implements LegalRepo {
  final ProfileRemoteDataSource remoteDataSource;

  LegalRepositoryImpl(this.remoteDataSource);

  @override
  Future<Result<CustomerLegalDocumentsResModel>> getLegalDocuments() => _safeCall(remoteDataSource.getLegalDocuments);

  @override
  Future<Result<CustomerLegalDocumentResModel>> getLegalDocument({required String id}) =>
      _safeCall(() => remoteDataSource.getLegalDocument(id: id));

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