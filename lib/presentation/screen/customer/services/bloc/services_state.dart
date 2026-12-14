import '../../../../../domain/model/customer_model/add_ons_model.dart';
import '../../../../../domain/model/customer_model/scheduled_visits_model.dart';

import '../../../../../domain/model/customer_model/add_ons_model.dart';

sealed class ServicesState {
  const ServicesState();
}

class ServicesInitialState extends ServicesState {
  const ServicesInitialState();
}

class ServicesLoadingState extends ServicesState {
  const ServicesLoadingState();
}

class ServicesLoadedState extends ServicesState {
  final AddOnsResModel response;
  const ServicesLoadedState(this.response);
}

class ServicesErrorState extends ServicesState {
  final String message;
  const ServicesErrorState(this.message);
}

/*class ServicesDataModel {
  final AddOnsData? addOnsData;
  final ScheduledVisitsData? scheduledVisitsData;

  const ServicesDataModel({
    this.addOnsData,
    this.scheduledVisitsData,
  });
}*/