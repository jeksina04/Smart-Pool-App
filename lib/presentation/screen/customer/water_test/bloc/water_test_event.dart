abstract class WaterTestEvent {
  const WaterTestEvent();
}

class FetchWaterTestHistoryEvent extends WaterTestEvent {
  final int weeks;
  const FetchWaterTestHistoryEvent({this.weeks = 8});
}