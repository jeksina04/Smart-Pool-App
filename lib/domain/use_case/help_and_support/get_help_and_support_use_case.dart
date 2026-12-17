import '../../../../core/error/result.dart';
import '../../model/customer_model/help_and_support_model.dart';
import '../../repo/customer_repo/customer_repo.dart';

class GetHelpAndSupportUseCase {
  final CustomerRepo _repository;

  GetHelpAndSupportUseCase(this._repository);

  Future<Result<HelpAndSupportResModel>> call() =>
      _repository.getHelpAndSupport();
}
