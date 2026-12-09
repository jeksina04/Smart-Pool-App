import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart' as dio;
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import 'api_constants.dart';
import '../storage/storage.dart';
import '../../presentation/service/navigation.dart';
import '../../presentation/service/technician_location_tracker.dart';

class ApiService {
  late dio.Dio _dio;

  ApiService() {
    _dio = dio.Dio(dio.BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(milliseconds: 120000),
        receiveTimeout: const Duration(milliseconds: 120000)));

    /**
     * set auth token if it exists in local
     */
    setAuthToken(GetIt.I.get<StorageService>().authToken);

    _dio.interceptors.add(
      dio.InterceptorsWrapper(
        onRequest: (dio.RequestOptions options, dio.RequestInterceptorHandler handler) {
          final method = options.method.toUpperCase();
          if (method == 'POST' ||
              method == 'PUT' ||
              method == 'PATCH' ||
              method == 'DELETE') {
            options.headers.putIfAbsent('Idempotency-Key', generateUuidV4);
          }
          options.headers.putIfAbsent('Accept', () => 'application/json');
          options.headers.putIfAbsent(
            'X-Client-Platform',
            () => Platform.isIOS ? 'ios' : 'android',
          );
          return handler.next(options);
        },
        onError: (dio.DioException error, dio.ErrorInterceptorHandler handler) {
          final isLogoutRequest =
              error.requestOptions.path.contains(logout);
          final statusCode = error.response?.statusCode;
          final dynamic data = error.response?.data;
          String errorMsg = '';
          if (data is Map) {
            errorMsg = (data['message'] ?? data['error'] ?? '').toString().toUpperCase();
          }

          if (!isLogoutRequest &&
              (statusCode == 401 ||
                  errorMsg.contains('UNAUTHORIZED') ||
                  errorMsg.contains('TOKEN_EXPIRED') ||
                  errorMsg.contains('INVALID_TOKEN'))) {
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
          return handler.next(error);
        },
      ),
    );

    _dio.interceptors
        .add(LogInterceptor(requestBody: true, responseBody: true));
  }

  static String generateUuidV4() {
    final rnd = Random.secure();
    final bytes = List<int>.generate(16, (_) => rnd.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20, 32)}';
  }

  Future<dio.Response<T>> get<T>(
          {required String url,
          Map<String, dynamic>? queryParams,
          bool isCompleteUrl = false}) =>
      isCompleteUrl
          ? _dio.getUri(Uri(path: url, queryParameters: queryParams))
          : _dio.get(url, queryParameters: queryParams);

  /// pass FormData.fromMap() as data in case of form data type
  Future<dio.Response<T>> post<T>({
    required String url,
    data,
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? headers,
    bool isCompleteUrl = false,
  }) {
    final dio.Options? options = (data is FormData || headers != null)
        ? dio.Options(
            contentType:
                data is FormData ? dio.Headers.formUrlEncodedContentType : null,
            headers: headers,
          )
        : null;
    return isCompleteUrl
        ? _dio.postUri(Uri(path: url, queryParameters: queryParams),
            data: data, options: options)
        : _dio.post(url,
            queryParameters: queryParams, data: data, options: options);
  }

  Future<dio.Response<T>> delete<T>(
          {required String url,
          data,
          Map<String, dynamic>? queryParams,
          bool isCompleteUrl = false}) =>
      isCompleteUrl
          ? _dio.deleteUri(Uri(path: url, queryParameters: queryParams),
              data: data)
          : _dio.delete(url, queryParameters: queryParams, data: data);

  Future<dio.Response<T>> patch<T>(
          {required String url,
          data,
          Map<String, dynamic>? queryParams,
          Map<String, dynamic>? headers,
          bool isCompleteUrl = false}) =>
      isCompleteUrl
          ? _dio.patchUri(Uri(path: url, queryParameters: queryParams),
              data: data,
              options: headers != null ? dio.Options(headers: headers) : null)
          : _dio.patch(url,
              queryParameters: queryParams,
              data: data,
              options: headers != null ? dio.Options(headers: headers) : null);

  Future<dio.Response<T>> put<T>(
          {required String url,
          data,
          Map<String, dynamic>? queryParams,
          bool isCompleteUrl = false}) =>
      isCompleteUrl
          ? _dio.putUri(Uri(path: url, queryParameters: queryParams),
              data: data)
          : _dio.put(url, queryParameters: queryParams, data: data);

  setAuthToken(String token) {
    if (token.isNotEmpty) {
      _dio.options.headers.addAll({"Authorization": "Bearer $token"});
    }
  }
}
