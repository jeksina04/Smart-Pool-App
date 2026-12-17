import '../../../../core/error/result.dart';
import '../../../model/customer_model/support_report_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetSupportReportOptionsUseCase {
  final CustomerRepo _repository;
  GetSupportReportOptionsUseCase(this._repository);

  Future<Result<SupportReportOptionsResModel>> call() =>
      _repository.getSupportReportOptions();
}