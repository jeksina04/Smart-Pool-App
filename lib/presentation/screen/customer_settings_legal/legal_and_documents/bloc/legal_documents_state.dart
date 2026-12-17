import '../../../../../domain/model/customer_model/legal_documents_model.dart';

sealed class LegalDocumentsState {
  const LegalDocumentsState();
}

class LegalDocumentsInitialState extends LegalDocumentsState {
  const LegalDocumentsInitialState();
}

class LegalDocumentsLoadingState extends LegalDocumentsState {
  const LegalDocumentsLoadingState();
}

class LegalDocumentsLoadedState extends LegalDocumentsState {
  final List<LegalDocumentModel> documents;

  const LegalDocumentsLoadedState(this.documents);
}

class LegalDocumentDetailLoadedState extends LegalDocumentsState {
  final LegalDocumentModel document;

  const LegalDocumentDetailLoadedState(this.document);
}

class LegalDocumentsErrorState extends LegalDocumentsState {
  final String message;

  const LegalDocumentsErrorState(this.message);
}
