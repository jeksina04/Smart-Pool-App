import 'dart:math';

import 'package:dio/dio.dart' as dio;
import 'package:get_it/get_it.dart';

import '../../util/uuid_util 2.dart';
import '../storage/storage.dart';
import '../../presentation/service/navigation.dart';
import '../../presentation/service/technician_location_tracker.dart';
import 'api_constants.dart';

class ApiService {
  late dio.Dio _dio;

  ApiService() {
    _dio = dio.Dio(
      dio.BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );

    _dio.interceptors.add(
      dio.InterceptorsWrapper(
        onRequest: (options, handler) async {
          final storage = GetIt.I.get<StorageService>();
          final token = storage.authToken;
          final role = storage.userRole;
          final techDeviceId = storage.techDeviceId;
          if (token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          if (role.isNotEmpty) {
            options.headers['X-User-Role'] = role;
          }
          if (techDeviceId.isNotEmpty) {
            options.headers['X-Tech-Device-ID'] = techDeviceId;
          }
          return handler.next(options);
        },
        onError: (dio.DioException error, handler) async {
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
        .add(dio.LogInterceptor(requestBody: true, responseBody: true));
  }

  static String generateUuidV4() => UuidUtil.generateV4();

  dio.Options _resolveOptions({
    data,
    dio.Options? options,
    Map<String, dynamic>? headers,
  }) {
    final opts = options?.copyWith() ?? dio.Options();
    if (data is dio.FormData && opts.contentType == null) {
      opts.contentType = dio.Headers.formUrlEncodedContentType;
    }
    if (headers != null && headers.isNotEmpty) {
      opts.headers = {...?opts.headers, ...headers};
    }
    return opts;
  }

  Future<dio.Response<T>> get<T>({
    required String url,
    Map<String, dynamic>? queryParams,
    bool isCompleteUrl = false,
    dio.Options? options,
    Map<String, dynamic>? headers,
  }) {
    final opts = _resolveOptions(options: options, headers: headers);
    return isCompleteUrl
        ? _dio.getUri(Uri(path: url, queryParameters: queryParams), options: opts)
        : _dio.get(url, queryParameters: queryParams, options: opts);
  }

  /// pass FormData.fromMap() as data in case of form data type
  Future<dio.Response<T>> post<T>({
    required String url,
    data,
    Map<String, dynamic>? queryParams,
    bool isCompleteUrl = false,
    dio.Options? options,
    Map<String, dynamic>? headers,
  }) {
    final opts = _resolveOptions(data: data, options: options, headers: headers);
    return isCompleteUrl
        ? _dio.postUri(Uri(path: url, queryParameters: queryParams), data: data, options: opts)
        : _dio.post(url, queryParameters: queryParams, data: data, options: opts);
  }

  Future<dio.Response<T>> delete<T>({
    required String url,
    data,
    Map<String, dynamic>? queryParams,
    bool isCompleteUrl = false,
    dio.Options? options,
    Map<String, dynamic>? headers,
  }) {
    final opts = _resolveOptions(data: data, options: options, headers: headers);
    return isCompleteUrl
        ? _dio.deleteUri(Uri(path: url, queryParameters: queryParams), data: data, options: opts)
        : _dio.delete(url, queryParameters: queryParams, data: data, options: opts);
  }

  Future<dio.Response<T>> patch<T>({
    required String url,
    data,
    Map<String, dynamic>? queryParams,
    bool isCompleteUrl = false,
    dio.Options? options,
    Map<String, dynamic>? headers,
  }) {
    final opts = _resolveOptions(data: data, options: options, headers: headers);
    return isCompleteUrl
        ? _dio.patchUri(Uri(path: url, queryParameters: queryParams), data: data, options: opts)
        : _dio.patch(url, queryParameters: queryParams, data: data, options: opts);
  }

  Future<dio.Response<T>> put<T>({
    required String url,
    data,
    Map<String, dynamic>? queryParams,
    bool isCompleteUrl = false,
    dio.Options? options,
    Map<String, dynamic>? headers,
  }) {
    final opts = _resolveOptions(data: data, options: options, headers: headers);
    return isCompleteUrl
        ? _dio.putUri(Uri(path: url, queryParameters: queryParams), data: data, options: opts)
        : _dio.put(url, queryParameters: queryParams, data: data, options: opts);
  }

  setAuthToken(String token) {
    if (token.isNotEmpty) {
      _dio.options.headers.addAll({"Authorization": "Bearer $token"});
    }
  }
}