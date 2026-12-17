import '../../../../core/error/result.dart';
import '../../../model/customer_model/switch_company_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class SwitchCompanyUseCase {
  final CustomerRepo _repository;
  SwitchCompanyUseCase(this._repository);

  Future<Result<SwitchCompanyResModel>> call({
    required String companyId,
    String? idempotencyKey,
  }) =>
      _repository.switchCompany(
        companyId: companyId,
        idempotencyKey: idempotencyKey,
      );
}