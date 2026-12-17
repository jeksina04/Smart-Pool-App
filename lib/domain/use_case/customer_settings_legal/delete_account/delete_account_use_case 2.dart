import '../../../../core/error/result.dart';
import '../../../model/customer_model/delete_account_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class DeleteAccountUseCase {
  final CustomerRepo _repository;
  DeleteAccountUseCase(this._repository);

  Future<Result<DeleteAccountResModel>> call({required String idempotencyKey}) =>
      _repository.deleteAccount(idempotencyKey: idempotencyKey);
}