import '../model/legal_documents_model.dart';
import '../repo/technician_routes_repo.dart';

class GetLegalDocuments {
  final TechnicianRoutesRepo _repo;

  GetLegalDocuments(this._repo);

  Future<LegalDocumentsResModel> call() => _repo.getLegalDocuments();
}

class GetLegalDocumentDetail {
  final TechnicianRoutesRepo _repo;

  GetLegalDocumentDetail(this._repo);

  Future<LegalDocumentDetailResModel> call(String idOrType) =>
      _repo.getLegalDocumentDetail(idOrType);
}
