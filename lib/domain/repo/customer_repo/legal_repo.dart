import '../../../core/error/result.dart';
import '../../model/customer_model/legal_documents_model.dart';

abstract class LegalRepo {
  Future<Result<LegalDocumentsResModel>> getLegalDocuments();

  Future<Result<LegalDocumentResModel>> getLegalDocument({
    required String id,
  });
}