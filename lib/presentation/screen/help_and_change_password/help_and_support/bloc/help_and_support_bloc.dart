import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../domain/use_case/help_and_support/get_help_and_support_use_case.dart';
import 'help_and_support_event.dart';
import 'help_and_support_state.dart';

class HelpAndSupportBloc
    extends Bloc<HelpAndSupportEvent, HelpAndSupportState> {
  final GetHelpAndSupportUseCase _getHelpAndSupportUseCase;

  HelpAndSupportBloc(this._getHelpAndSupportUseCase)
      : super(const HelpAndSupportInitialState()) {
    on<FetchHelpAndSupportEvent>((event, emit) async {
      emit(const HelpAndSupportLoadingState());

      try {
        final result = await _getHelpAndSupportUseCase();

        if (result.isFailure) {
          emit(
            HelpAndSupportErrorState(
              result.failureOrNull?.message ??
                  'Failed to load help and support.',
            ),
          );
          return;
        }

        final data = result.dataOrNull?.data;

        if (data == null) {
          emit(
            const HelpAndSupportErrorState(
              'Help and support information is unavailable.',
            ),
          );
          return;
        }

        emit(HelpAndSupportLoadedState(data));
      } catch (e) {
        emit(
          HelpAndSupportErrorState(
            'Failed to load help and support. Please try again.',
          ),
        );
      }
    });
  }
}