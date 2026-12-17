abstract class VisitDetailEvent {
  const VisitDetailEvent();
}

class FetchVisitDetailEvent extends VisitDetailEvent {
  final String visitId;

  const FetchVisitDetailEvent({required this.visitId});
}