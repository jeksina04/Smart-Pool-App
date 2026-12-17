import '../../../../core/error/result.dart';
import '../../../model/customer_model/support_report_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class CreateSupportReportUseCase {
  final CustomerRepo _repository;
  CreateSupportReportUseCase(this._repository);

  Future<Result<CreateSupportReportResModel>> call({
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) =>
      _repository.createSupportReport(
        body: body,
        idempotencyKey: idempotencyKey,
      );
}