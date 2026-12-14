import '../../../../core/error/result.dart';
import '../../../model/customer_model/quote_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetQuotesUseCase {
  final CustomerRepo _repository;
  GetQuotesUseCase(this._repository);

  Future<Result<QuotesResModel>> call() => _repository.getQuotes();
}