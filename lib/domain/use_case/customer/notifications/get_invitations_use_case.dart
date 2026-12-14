import '../../../../core/error/result.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetInvitationsUseCase {
  final CustomerRepo _repository;
  GetInvitationsUseCase(this._repository);

  Future<Result<Map<String, dynamic>>> call() => _repository.getInvitations();
}