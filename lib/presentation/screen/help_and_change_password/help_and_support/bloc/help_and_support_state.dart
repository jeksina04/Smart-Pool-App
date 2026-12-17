import '../../../../../domain/model/customer_model/help_and_support_model.dart';

sealed class HelpAndSupportState {
  const HelpAndSupportState();
}

class HelpAndSupportInitialState extends HelpAndSupportState {
  const HelpAndSupportInitialState();
}

class HelpAndSupportLoadingState extends HelpAndSupportState {
  const HelpAndSupportLoadingState();
}

class HelpAndSupportLoadedState extends HelpAndSupportState {
  final HelpAndSupportData data;

  const HelpAndSupportLoadedState(this.data);
}

class HelpAndSupportErrorState extends HelpAndSupportState {
  final String message;

  const HelpAndSupportErrorState(this.message);
}