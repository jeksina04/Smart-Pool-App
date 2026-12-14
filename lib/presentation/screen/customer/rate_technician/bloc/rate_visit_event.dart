abstract class RateVisitEvent {
  const RateVisitEvent();
}

class SubmitVisitRatingEvent extends RateVisitEvent {
  final String visitId;
  final int rating;
  final String? feedback;
  final String? idempotencyKey;

  const SubmitVisitRatingEvent({
    required this.visitId,
    required this.rating,
    this.feedback,
    this.idempotencyKey,
  });
}