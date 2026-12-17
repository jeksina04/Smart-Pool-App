import '../../../../core/error/result.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class AcceptInvitationUseCase {
  final CustomerRepo _repository;
  AcceptInvitationUseCase(this._repository);

  Future<Result<Map<String, dynamic>>> call({required String id}) =>
      _repository.acceptInvitation(id: id);
}