import '../../../../core/error/result.dart';
import '../../../repo/customer_repo/customer_repo.dart';

class UploadPhotoBytesUseCase {
  final CustomerRepo _repository;
  UploadPhotoBytesUseCase(this._repository);

  Future<Result<void>> call({
    required String uploadUrl,
    required List<int> bytes,
  }) =>
      _repository.uploadPhotoBytes(uploadUrl: uploadUrl, bytes: bytes);
}