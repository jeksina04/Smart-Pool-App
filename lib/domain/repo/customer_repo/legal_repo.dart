import '../../../core/error/result.dart';
import '../../model/customer_model/customer_legal_documents_model.dart';

abstract class LegalRepo {
  Future<Result<CustomerLegalDocumentsResModel>> getLegalDocuments();

  Future<Result<CustomerLegalDocumentResModel>> getLegalDocument({
    required String id,
  });
}