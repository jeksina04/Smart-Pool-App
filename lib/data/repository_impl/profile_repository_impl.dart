import 'package:dio/dio.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../domain/entity/customer_profile.dart';
import '../../../domain/model/customer_model/customer_history_model.dart';
import '../../../domain/model/customer_model/customer_invoices_model.dart';
import '../../../domain/model/customer_model/customer_licence_model.dart';
import '../../../domain/model/customer_model/customer_plan_model.dart';
import '../../../domain/model/customer_model/customer_profile_model.dart';
import '../../../domain/model/customer_model/delete_account_model.dart';
import '../../../domain/model/customer_model/logout_model.dart';
import '../../../domain/repo/customer_repo/profile_repo.dart';
import '../data_source/remote/profile_remote_data_source.dart';
import '../data_source/remote/visits_remote_data_source.dart';
import '../mapper/customer_profile_mapper.dart';

class ProfileRepositoryImpl implements ProfileRepo {
  final ProfileRemoteDataSource profileDS;
  final VisitsRemoteDataSource visitsDS;

  ProfileRepositoryImpl({
    required this.profileDS,
    required this.visitsDS,
  });

  @override
  Future<Result<CustomerProfileResModel>> getCustomerProfile() => _safeCall(profileDS.getCustomerProfile);

  @override
  Future<Result<CustomerPlanResModel>> getCustomerPlan() => _safeCall(profileDS.getCustomerPlan);

  @override
  Future<Result<CustomerInvoicesResModel>> getCustomerInvoices() => _safeCall(profileDS.getCustomerInvoices);

  @override
  Future<Result<CustomerLicenceResModel>> getCustomerLicence() => _safeCall(profileDS.getCustomerLicence);

  @override
  Future<Result<CustomerHistoryResModel>> getCustomerHistory({String? kind, int limit = 20}) =>
      _safeCall(() => visitsDS.getCustomerHistory(kind: kind, limit: limit));

  @override
  Future<Result<LogoutResModel>> logoutUser({required String refreshToken, String? idempotencyKey}) =>
      _safeCall(() => profileDS.logoutUser(refreshToken: refreshToken, idempotencyKey: idempotencyKey));

  @override
  Future<Result<DeleteAccountResModel>> deleteAccount({required String idempotencyKey}) =>
      _safeCall(() => profileDS.deleteAccount(idempotencyKey: idempotencyKey));

  @override
  Future<Result<CustomerProfileEntity>> getCustomerProfileData() async {
    try {
      final dto = await profileDS.getCustomerProfile();
      if (dto.data == null) return const FailureResult(ServerFailure("No profile data found."));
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