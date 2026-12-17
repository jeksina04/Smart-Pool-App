import '../../../../core/error/result.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class DeclineInvitationUseCase {
  final CustomerRepo _repository;
  DeclineInvitationUseCase(this._repository);

  Future<Result<Map<String, dynamic>>> call({required String id}) =>
      _repository.declineInvitation(id: id);
}