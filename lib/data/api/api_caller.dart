import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../storage/storage.dart';
import '../../presentation/service/navigation.dart';
import '../../presentation/service/technician_location_tracker.dart';
import 'api_service.dart';

class ApiException implements HttpException {
  final int? statusCode;
  final String? code;
  final Map<String, dynamic>? details;
  @override
  final String message;

  const ApiException(
      this.message, {
        this.statusCode,
        this.code,
        this.details,
      });

  @override
  Uri? get uri => null;

  @override
  String toString() => message;
}

mixin class ApiCaller {
  final apiCaller = GetIt.I.get<ApiService>();

  execute(Future<Response> apiCall, {bool redirectOnUnauthorized = true}) async {
    final response = await executeResponse(
      apiCall,
      redirectOnUnauthorized: redirectOnUnauthorized,
    );
    return response?.data;
  }

  Future<Response?> executeResponse(
      Future<Response> apiCall, {
        bool redirectOnUnauthorized = true,
      }) async {
    var message = "Something went wrong";
    int? statusCode;
    String? errorCode;
    Map<String, dynamic>? details;
    try {
      if (await _isInternetConnected()) {
        return await apiCall;
      }
      return null;
    } catch (e) {
      if (e is DioException) {
        statusCode = e.response?.statusCode;
        final resData = e.response?.data;

        if (resData is Map && resData['error'] is Map) {
          errorCode = resData['error']['code']?.toString();
        } else if (resData is Map && resData['code'] != null) {
          errorCode = resData['code']?.toString();
        }

        if (resData is Map) {
          final rawDetails = resData['details'] ??
              (resData['error'] is Map ? resData['error']['details'] : null);
          if (rawDetails is Map<String, dynamic>) {
            details = rawDetails;
          } else if (rawDetails is Map) {
            details = Map<String, dynamic>.from(rawDetails);
          }
        }

        if (resData is Map &&
            resData['error'] is Map &&
            resData['error']['message'] != null) {
          message = resData['error']['message'].toString();
        } else if (resData is Map && resData['message'] != null) {
          message = resData['message'].toString();
        } else if (resData is Map && resData['error'] != null) {
          final errObj = resData['error'];
          if (errObj is Map && errObj['message'] != null) {
            message = errObj['message'].toString();
          } else if (errObj is String) {
            message = errObj;
          } else {
            message = errObj.toString();
          }
        } else if (e.message != null && e.message!.isNotEmpty) {
          message = e.message!;
        } else {
          message = e.error?.toString() ?? "Something went wrong";
        }

        final upperMsg = message.toUpperCase();
        if (redirectOnUnauthorized &&
            (statusCode == 401 ||
                upperMsg.contains('UNAUTHORIZED') ||
                upperMsg.contains('TOKEN_EXPIRED') ||
                upperMsg.contains('INVALID_TOKEN'))) {
          _handleUnauthorized();
        }
      } else if (e is HttpException) {
        message = e.message;
        final upperMsg = message.toUpperCase();
        if (redirectOnUnauthorized &&
            (upperMsg.contains('UNAUTHORIZED') ||
                upperMsg.contains('TOKEN_EXPIRED') ||
                upperMsg.contains('INVALID_TOKEN'))) {
          _handleUnauthorized();
        }
      }
      throw ApiException(
        message,
        statusCode: statusCode,
        code: errorCode,
        details: details,
      );
    }
  }

  void _handleUnauthorized() {
    try {
      GetIt.I.get<TechnicianLocationTracker>().stop();
    } catch (_) {}
    try {
      final storage = GetIt.I.get<StorageService>();
      storage.clear();
      final nav = GetIt.I.get<NavigationService>();
      nav.pushNamedAndRemoveUntil(Routes.login);
    } catch (_) {}
  }

  Future<bool> _isInternetConnected() async {
    var connectivityResult = await Connectivity().checkConnectivity();

    if (connectivityResult.any((r) => r != ConnectivityResult.none)) {
      return true;
    } else {
      throw const HttpException("Internet not connected");
    }
  }
}