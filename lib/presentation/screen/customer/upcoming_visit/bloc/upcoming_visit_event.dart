abstract class UpcomingVisitEvent {
  const UpcomingVisitEvent();
}

class FetchUpcomingVisitDetailEvent extends UpcomingVisitEvent {
  final String visitId;
  const FetchUpcomingVisitDetailEvent(this.visitId);
}

class UpdateUpcomingVisitNoteEvent extends UpcomingVisitEvent {
  final String visitId;
  final String note;
  final String? idempotencyKey;

  const UpdateUpcomingVisitNoteEvent({
    required this.visitId,
    required this.note,
    this.idempotencyKey,
  });
}

class SubmitRescheduleRequestEvent extends UpcomingVisitEvent {
  final String visitId;
  final String preferredDate;
  final String? notes;
  final String? idempotencyKey;

  const SubmitRescheduleRequestEvent({
    required this.visitId,
    required this.preferredDate,
    this.notes,
    this.idempotencyKey,
  });
}