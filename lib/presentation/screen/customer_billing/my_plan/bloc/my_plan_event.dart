abstract class MyPlanEvent {
  const MyPlanEvent();
}

class FetchMyPlanEvent extends MyPlanEvent {
  const FetchMyPlanEvent();
}

class SubmitPlanChangeRequestEvent extends MyPlanEvent {
  final String? desiredPlanId;
  final String? desiredFrequency;
  final String? notes;

  const SubmitPlanChangeRequestEvent({
    this.desiredPlanId,
    this.desiredFrequency,
    this.notes,
  });
}