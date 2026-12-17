import '../../../../core/error/result.dart';
import '../../../model/customer_model/customer_notification_model.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class GetNotificationsUseCase {
  final CustomerRepo _repository;

  GetNotificationsUseCase(this._repository);

  Future<Result<NotificationResModel>> call({int limit = 50}) {
    return _repository.getNotifications(limit: limit);
  }
}