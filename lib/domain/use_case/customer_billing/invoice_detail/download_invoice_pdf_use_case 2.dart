import '../../../../core/error/result.dart';
import '../../../repo/customer_billing_repo/customer_billing_repo.dart';

class DownloadInvoicePdfUseCase {
  final CustomerBillingRepo _repository;
  DownloadInvoicePdfUseCase(this._repository);

  Future<Result<List<int>>> call({required String id}) =>
      _repository.downloadInvoicePdf(id: id);
}