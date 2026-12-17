import 'package:dio/dio.dart';

import '../../../../data/api/api_caller.dart';
import '../../../../data/api/api_constants.dart' as api_constants;
import 'package:flutter_skeleton/domain/model/customer_model/payment_methods_model.dart';

abstract class CustomerBillingRemoteDataSource {
  Future<PaymentMethodsModel> getPaymentMethods();

  Future<PaymentMethodsModel> addPaymentMethod({
    required String paymentMethodToken,
    bool isDefault = false,
    required String idempotencyKey,
  });

  Future<PaymentMethodsModel> updatePaymentMethod({
    required String paymentMethodId,
    bool? isDefault,
    bool? autoPayEnabled,
    required String idempotencyKey,
  });

  Future<PaymentMethodsModel> removePaymentMethod({
    required String paymentMethodId,
    required String idempotencyKey,
  });
}

class CustomerBillingRemoteDataSourceImpl
    with ApiCaller
    implements CustomerBillingRemoteDataSource {

  Map<String, dynamic> _parseResponse(dynamic response) {
    if (response is Map<String, dynamic>) {
      return response;
    }

    throw const FormatException(
        'Invalid payment methods response.',
    );
  }

  Future<PaymentMethodsModel> _parse(
      Future<Response> request,
      ) async {
    final response = await request;

    final model = PaymentMethodsModel.fromJson(
      _parseResponse(response.data),
    );

    if (model.success != true) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: model.message ?? 'Payment request failed.',
        type: DioExceptionType.badResponse,
      );
    }

    return model;
  }

  @override
  Future<PaymentMethodsModel> getPaymentMethods() {
    return _parse(
      apiCaller.get(
        url: api_constants.customerPaymentMethods,
      ),
    );
  }

  @override
  Future<PaymentMethodsModel> addPaymentMethod({
    required String paymentMethodToken,
    bool isDefault = false,
    required String idempotencyKey,
  }) {
    return _parse(
      apiCaller.post(
        url: api_constants.customerPaymentMethods,
        data: {
          'paymentMethodToken': paymentMethodToken,
          'isDefault': isDefault,
        },
        options: Options(
          headers: {
            'Idempotency-Key': idempotencyKey,
          },
        ),
      ),
    );
  }

  @override
  Future<PaymentMethodsModel> updatePaymentMethod({
    required String paymentMethodId,
    bool? isDefault,
    bool? autoPayEnabled,
    required String idempotencyKey,
  }) {
    final body = <String, dynamic>{};

    if (isDefault != null) {
      body['isDefault'] = isDefault;
    }

    if (autoPayEnabled != null) {
      body['autoPayEnabled'] = autoPayEnabled;
    }

    return _parse(
      apiCaller.patch(
        url: '${api_constants.customerPaymentMethods}/$paymentMethodId',
        data: body,
        options: Options(
          headers: {
            'Idempotency-Key': idempotencyKey,
          },
        ),
      ),
    );
  }

  @override
  Future<PaymentMethodsModel> removePaymentMethod({
    required String paymentMethodId,
    required String idempotencyKey,
  }) {
    return _parse(
      apiCaller.delete(
        url: '${api_constants.customerPaymentMethods}/$paymentMethodId',
        data: <String, dynamic>{},
        options: Options(
          contentType: Headers.jsonContentType,
          headers: {
            'Idempotency-Key': idempotencyKey,
          },
        ),
      ),
    );
  }
}