import 'package:dio/dio.dart';
import '../../../../data/api/api_caller.dart';
import '../../../../data/api/api_constants.dart' as api_constants;
import '../../../domain/model/customer_model/add_on_checkout_model.dart';
import '../../../domain/model/customer_model/add_ons_model.dart';
import '../../../domain/model/customer_model/service_request_model.dart';

abstract class AddOnsRemoteDataSource {
  Future<AddOnsResModel> getAddOns();
  Future<AddOnDetailResModel> getAddOnDetail({required String id});
  Future<AddOnQuoteResModel> quoteAddOn({
    required String addOnId,
    String? paymentMethodId,
    String? idempotencyKey,
  });
  Future<AddOnOrderResModel> createAddOnOrder({
    required String addOnId,
    String? paymentMethodId,
    int? acceptedFeeInCents,
    List<String>? photoKeys,
    String? notes,
    String? preferredDate,
    String? idempotencyKey,
  });
  Future<CancelAddOnOrderResModel> cancelAddOnOrder({
    required String workOrderId,
    String? idempotencyKey,
  });
  Future<UploadUrlResModel> getPhotoUploadUrl({required String clientUuid});
  Future<void> uploadPhotoBytes({required String uploadUrl, required List<int> bytes});
}

class AddOnsRemoteDataSourceImpl with ApiCaller implements AddOnsRemoteDataSource {
  @override
  Future<AddOnsResModel> getAddOns() async {
    var data = await execute(apiCaller.get(url: api_constants.customerAddOns));
    return AddOnsResModel.fromJson(data);
  }

  @override
  Future<AddOnDetailResModel> getAddOnDetail({required String id}) async {
    var data = await execute(apiCaller.get(url: '${api_constants.customerAddOns}/$id'));
    return AddOnDetailResModel.fromJson(data);
  }

  @override
  Future<AddOnQuoteResModel> quoteAddOn({
    required String addOnId,
    String? paymentMethodId,
    String? idempotencyKey,
  }) async {
    final body = {if (paymentMethodId != null && paymentMethodId.isNotEmpty) 'paymentMethodId': paymentMethodId};
    final key = (idempotencyKey != null && idempotencyKey.isNotEmpty)
        ? idempotencyKey
        : 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(url: '${api_constants.customerAddOns}/$addOnId/quote', data: body, options: options),
    );
    return AddOnQuoteResModel.fromJson(data);
  }

  @override
  Future<AddOnOrderResModel> createAddOnOrder({
    required String addOnId,
    String? paymentMethodId,
    int? acceptedFeeInCents,
    List<String>? photoKeys,
    String? notes,
    String? preferredDate,
    String? idempotencyKey,
  }) async {
    final body = {
      if (paymentMethodId != null && paymentMethodId.isNotEmpty) 'paymentMethodId': paymentMethodId,
      if (acceptedFeeInCents != null) 'acceptedFeeInCents': acceptedFeeInCents,
      if (photoKeys != null && photoKeys.isNotEmpty) 'photoKeys': photoKeys,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
      if (preferredDate != null && preferredDate.isNotEmpty) 'preferredDate': preferredDate,
    };
    final key = (idempotencyKey != null && idempotencyKey.isNotEmpty)
        ? idempotencyKey
        : 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(url: '${api_constants.customerAddOns}/$addOnId/order', data: body, options: options),
    );
    return AddOnOrderResModel.fromJson(data);
  }

  @override
  Future<CancelAddOnOrderResModel> cancelAddOnOrder({
    required String workOrderId,
    String? idempotencyKey,
  }) async {
    final key = (idempotencyKey != null && idempotencyKey.isNotEmpty)
        ? idempotencyKey
        : 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(
        url: '${api_constants.customerAddOnOrders}/$workOrderId/cancel',
        data: {},
        options: options,
      ),
    );
    return CancelAddOnOrderResModel.fromJson(data);
  }

  @override
  Future<UploadUrlResModel> getPhotoUploadUrl({required String clientUuid}) async {
    final key = 'key_${DateTime.now().microsecondsSinceEpoch}';
    final options = Options(headers: {'Idempotency-Key': key});

    var data = await execute(
      apiCaller.post(
        url: '/api/mob/customer/uploads',
        data: {
          'purpose': 'request_photo',
          'mimeType': 'image/jpeg',
          'clientUuid': clientUuid,
        },
        options: options,
      ),
    );
    return UploadUrlResModel.fromJson(data);
  }

  @override
  Future<void> uploadPhotoBytes({required String uploadUrl, required List<int> bytes}) async {
    await Dio().put(
      uploadUrl,
      data: bytes,
      options: Options(headers: {'Content-Type': 'image/jpeg'}),
    );
  }
}