import '../../../../core/error/result.dart';
import '../../../model/customer_model/customer_invoices_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetCustomerInvoicesUseCase {
  final CustomerRepo _repository;
  GetCustomerInvoicesUseCase(this._repository);

  Future<Result<CustomerInvoicesResModel>> call() =>
      _repository.getCustomerInvoices();
}