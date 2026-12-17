import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../domain/use_case/customer_settings_legal/legal_documents/get_legal_document_use_case.dart';
import '../../../../../domain/use_case/customer_settings_legal/legal_documents/get_legal_documents_use_case.dart';
import 'legal_documents_event.dart';
import 'legal_documents_state.dart';

class LegalDocumentsBloc
    extends Bloc<LegalDocumentsEvent, LegalDocumentsState> {
  final GetLegalDocumentsUseCase _getLegalDocumentsUseCase;
  final GetLegalDocumentUseCase _getLegalDocumentUseCase;

  LegalDocumentsBloc(
      this._getLegalDocumentsUseCase,
      this._getLegalDocumentUseCase,
      ) : super(const LegalDocumentsInitialState()) {

    on<FetchLegalDocumentsEvent>((event, emit) async {
      emit(const LegalDocumentsLoadingState());

      final result = await _getLegalDocumentsUseCase();

      if (result.isFailure) {
        emit(
          LegalDocumentsErrorState(
            result.failureOrNull?.message ??
                'Unable to load legal documents.',
          ),
        );
        return;
      }

      final documents =
          result.dataOrNull?.data?.documents ?? const [];

      emit(LegalDocumentsLoadedState(documents));
    });

    on<FetchLegalDocumentEvent>((event, emit) async {
      emit(const LegalDocumentsLoadingState());

      final result = await _getLegalDocumentUseCase(
        id: event.id,
      );

      if (result.isFailure) {
        emit(
          LegalDocumentsErrorState(
            result.failureOrNull?.message ??
                'Unable to load this document.',
          ),
        );
        return;
      }

      final document = result.dataOrNull?.data;

      if (document == null) {
        emit(
          const LegalDocumentsErrorState(
            'Document information is unavailable.',
          ),
        );
        return;
      }

      emit(LegalDocumentDetailLoadedState(document));
    });
  }
}
