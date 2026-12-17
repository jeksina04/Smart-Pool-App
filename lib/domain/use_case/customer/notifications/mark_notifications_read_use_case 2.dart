import '../../../../core/error/result.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class MarkNotificationsReadUseCase {
  final CustomerRepo _repository;
  MarkNotificationsReadUseCase(this._repository);

  Future<Result<void>> call({String? readThrough, String? notificationId}) =>
      _repository.markNotificationsRead(readThrough: readThrough, notificationId: notificationId);
}