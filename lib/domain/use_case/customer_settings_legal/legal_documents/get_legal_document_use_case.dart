import '../../../../core/error/result.dart';
import '../../../model/customer_model/customer_legal_documents_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetLegalDocumentUseCase {
  final CustomerRepo _repository;

  GetLegalDocumentUseCase(this._repository);

  Future<Result<CustomerLegalDocumentResModel>> call({
    required String id,
  }) {
    return _repository.getLegalDocument(id: id);
  }
}
