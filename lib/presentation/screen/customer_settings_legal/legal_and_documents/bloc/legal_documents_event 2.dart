abstract class LegalDocumentsEvent {
  const LegalDocumentsEvent();
}

class FetchLegalDocumentsEvent extends LegalDocumentsEvent {
  const FetchLegalDocumentsEvent();
}

class FetchLegalDocumentEvent extends LegalDocumentsEvent {
  final String id;

  const FetchLegalDocumentEvent(this.id);
}
