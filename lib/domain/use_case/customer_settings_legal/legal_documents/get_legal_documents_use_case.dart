import '../../../../core/error/result.dart';
import '../../../model/customer_model/customer_legal_documents_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetLegalDocumentsUseCase {
  final CustomerRepo _repository;

  GetLegalDocumentsUseCase(this._repository);

  Future<Result<CustomerLegalDocumentsResModel>> call() {
    return _repository.getLegalDocuments();
  }
}
