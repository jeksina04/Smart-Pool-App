import 'package:dio/dio.dart';
import 'package:flutter_skeleton/domain/model/customer_model/customer_plan_model.dart';
import 'package:flutter_skeleton/domain/model/customer_model/invoice_detail_model.dart';
import 'package:flutter_skeleton/domain/model/customer_model/pay_invoice_model.dart';
import 'package:flutter_skeleton/domain/model/customer_model/payment_methods_model.dart';

import '../../core/error/failure.dart';
import '../../core/error/result.dart';
import '../../domain/repo/customer_billing_repo/customer_billing_repo.dart';
import '../data_source/remote/my_plan_remote_data_source.dart';
import '../data_source/remote/pay_invoice_remote_data_source.dart';
import '../data_source/remote/payment_methods_remote_data_source.dart';

class CustomerBillingRepositoryImpl implements CustomerBillingRepo {
  final CustomerBillingRemoteDataSource remoteDataSource;
  final PayInvoiceRemoteDataSource payInvoiceRemoteDataSource;
  final MyPlanRemoteDataSource myPlanRemoteDataSource;

  CustomerBillingRepositoryImpl({
    required this.remoteDataSource,
    required this.payInvoiceRemoteDataSource,
    required this.myPlanRemoteDataSource,
  });

  @override
  Future<Result<PaymentMethodsModel>> getPaymentMethods() =>
      _safeCall(remoteDataSource.getPaymentMethods);

  @override
  Future<Result<PaymentMethodsModel>> addPaymentMethod({
    required String paymentMethodToken,
    bool isDefault = false,
    required String idempotencyKey,
  }) =>
      _safeCall(
            () => remoteDataSource.addPaymentMethod(
          paymentMethodToken: paymentMethodToken,
          isDefault: isDefault,
          idempotencyKey: idempotencyKey,
        ),
        isAddingCard: true,
      );

  @override
  Future<Result<PaymentMethodsModel>> updatePaymentMethod({
    required String paymentMethodId,
    bool? isDefault,
    bool? autoPayEnabled,
    required String idempotencyKey,
  }) =>
      _safeCall(
            () => remoteDataSource.updatePaymentMethod(
          paymentMethodId: paymentMethodId,
          isDefault: isDefault,
          autoPayEnabled: autoPayEnabled,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
  Future<Result<PaymentMethodsModel>> removePaymentMethod({
    required String paymentMethodId,
    required String idempotencyKey,
  }) =>
      _safeCall(
            () => remoteDataSource.removePaymentMethod(
          paymentMethodId: paymentMethodId,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
  Future<Result<InvoiceDetailResModel>> getInvoiceDetail({required String id}) =>
      _safePayCall(() => payInvoiceRemoteDataSource.getInvoiceDetail(id: id));

  @override
  Future<Result<List<int>>> downloadInvoicePdf({required String id}) =>
      _safePayCall(() => payInvoiceRemoteDataSource.downloadInvoicePdf(id: id));

  @override
  Future<Result<InvoiceFeeQuoteResModel>> getInvoiceFeeQuote({
    required String invoiceId,
    required String paymentMethodId,
    required String idempotencyKey,
  }) =>
      _safePayCall(
            () => payInvoiceRemoteDataSource.getInvoiceFeeQuote(
          invoiceId: invoiceId,
          paymentMethodId: paymentMethodId,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
  Future<Result<PayInvoiceResModel>> payInvoice({
    required String invoiceId,
    required String paymentMethodId,
    required int acceptedFeeInCents,
    required String idempotencyKey,
  }) =>
      _safePayCall(
            () => payInvoiceRemoteDataSource.payInvoice(
          invoiceId: invoiceId,
          paymentMethodId: paymentMethodId,
          acceptedFeeInCents: acceptedFeeInCents,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
  Future<Result<PayAllQuoteResModel>> getPayAllQuote({
    required String paymentMethodId,
    required String idempotencyKey,
  }) =>
      _safePayCall(
            () => payInvoiceRemoteDataSource.getPayAllQuote(
          paymentMethodId: paymentMethodId,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
  Future<Result<PayAllResModel>> payAllInvoices({
    required String paymentMethodId,
    required int acceptedFeeInCents,
    required String idempotencyKey,
  }) =>
      _safePayCall(
            () => payInvoiceRemoteDataSource.payAllInvoices(
          paymentMethodId: paymentMethodId,
          acceptedFeeInCents: acceptedFeeInCents,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
  Future<Result<PlanChangeRequestResModel>> requestPlanChange({
    String? desiredPlanId,
    String? desiredFrequency,
    String? notes,
    required String idempotencyKey,
  }) =>
      _safePayCall(
            () => myPlanRemoteDataSource.requestPlanChange(
          desiredPlanId: desiredPlanId,
          desiredFrequency: desiredFrequency,
          notes: notes,
          idempotencyKey: idempotencyKey,
        ),
      );

  Future<Result<T>> _safePayCall<T>(Future<T> Function() request) async {
    try {
      final response = await request();
      return Success(response);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final body = e.response?.data;
      String? msg;
      if (body is Map) {
        msg = body['message']?.toString() ??
            body['error']?['message']?.toString();
      }

      if (statusCode == 409) {
        return FailureResult(ServerFailure(
            msg ?? 'Fee structure has changed. Please confirm again.',
            statusCode: statusCode));
      }
      if (statusCode == 402) {
        return FailureResult(ServerFailure(
            msg ?? 'Payment failed. Please try a different card.',
            statusCode: statusCode));
      }
      if (statusCode == 429) {
        return FailureResult(ServerFailure(
            msg ?? 'Too many attempts. Please try again later.',
            statusCode: statusCode));
      }

      return FailureResult(ServerFailure(msg ?? 'Payment request failed.',
          statusCode: statusCode));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  Future<Result<PaymentMethodsModel>> _safeCall(
      Future<PaymentMethodsModel> Function() request, {
        bool isAddingCard = false,
      }) async {
    try {
      final response = await request();

      if (response.success != true) {
        return FailureResult(
          ServerFailure(
            response.message ?? 'Payment request failed.',
          ),
        );
      }

      return Success(response);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final responseBody = e.response?.data;

      String? errorCode;
      String? message;

      if (responseBody is Map) {
        final error = responseBody['error'];

        if (error is Map) {
          errorCode = error['code']?.toString();
          message = error['message']?.toString();
        }

        message ??= responseBody['message']?.toString();
      }

      if (statusCode == 401) {
        return const FailureResult(
          UnauthorizedFailure(),
        );
      }

      if (statusCode == 409) {
        if (isAddingCard) {
          return FailureResult(
            PaymentMethodsUnavailableFailure(),
          );
        }

        return FailureResult(
          PaymentConflictFailure(
            errorCode == 'NOT_DEFAULT'
                ? 'Auto-pay requires the default payment method.'
                : message ?? 'Payment method conflict.',
          ),
        );
      }

      if (statusCode == 422) {
        return FailureResult(
          ValidationFailure(
            message ?? 'Invalid payment method.',
            statusCode: statusCode,
          ),
        );
      }

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        return const FailureResult(NetworkFailure());
      }

      return FailureResult(
        ServerFailure(
          message ?? e.message ?? 'Payment request failed.',
          statusCode: statusCode,
        ),
      );
    } on FormatException catch (e) {
      return FailureResult(
        UnknownFailure(e.message),
      );
    } catch (e) {
      return FailureResult(
        UnknownFailure(e.toString()),
      );
    }
  }
}