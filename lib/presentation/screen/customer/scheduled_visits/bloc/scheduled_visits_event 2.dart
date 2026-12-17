abstract class ScheduledVisitsEvent {
  const ScheduledVisitsEvent();
}

class FetchScheduledVisitsEvent extends ScheduledVisitsEvent {
  const FetchScheduledVisitsEvent();
}

class MarkVisitUnavailableEvent extends ScheduledVisitsEvent {
  final String visitId;
  final String reason;
  final String? note;
  final String? idempotencyKey;

  const MarkVisitUnavailableEvent({
    required this.visitId,
    required this.reason,
    this.note,
    this.idempotencyKey,
  });
}

class MarkVisitAvailableEvent extends ScheduledVisitsEvent {
  final String visitId;
  final String? idempotencyKey;

  const MarkVisitAvailableEvent({
    required this.visitId,
    this.idempotencyKey,
  });
}