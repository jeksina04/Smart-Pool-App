import '../../../../core/error/result.dart';
import '../../../model/customer_model/invoice_detail_model.dart';
import '../../../repo/customer_billing_repo/customer_billing_repo.dart';

class GetInvoiceDetailUseCase {
  final CustomerBillingRepo _repository;
  GetInvoiceDetailUseCase(this._repository);

  Future<Result<InvoiceDetailResModel>> call({required String id}) =>
      _repository.getInvoiceDetail(id: id);
}