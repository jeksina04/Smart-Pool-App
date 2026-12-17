import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_skeleton/presentation/screen/customer/visit_detail/bloc/visit_detail_state.dart';
import '../../../../../domain/use_case/customer/visits/get_visit_detail_use_case.dart';
import 'visit_detail_event.dart';

class VisitDetailBloc extends Bloc<VisitDetailEvent, VisitDetailState> {
  final GetVisitDetailUseCase _getVisitDetailUseCase;

  VisitDetailBloc(this._getVisitDetailUseCase) : super(const VisitDetailInitialState()) {
    on<FetchVisitDetailEvent>((event, emit) async {
      emit(const VisitDetailLoadingState());

      final result = await _getVisitDetailUseCase(visitId: event.visitId);

      result.fold(
        onFailure: (failure) => emit(VisitDetailErrorState(failure.message)),
        onSuccess: (data) => emit(VisitDetailLoadedState(data)),
      );
    });
  }
}