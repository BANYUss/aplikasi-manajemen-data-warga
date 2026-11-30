import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient({
    required SharedPreferences prefs,
    VoidCallback? onUnauthorized,
  })  : _prefs = prefs,
        _onUnauthorized = onUnauthorized {
    _dio = Dio(
      BaseOptions(
        baseUrl: currentBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 15),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.baseUrl = currentBaseUrl;
          final token = _prefs.getString(AppConstants.tokenKey);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          } else {
            options.headers.remove('Authorization');
          }
          if (options.data is FormData) {
            options.headers.remove('Content-Type');
            options.contentType = null;
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final statusCode = error.response?.statusCode;
          final path = error.requestOptions.path;
          final isLoginRequest =
              path.endsWith('/login') || path == 'login';

          if (statusCode == 401 && !isLoginRequest) {
            await _prefs.remove(AppConstants.tokenKey);
            await _prefs.remove(AppConstants.userKey);
            _onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  final SharedPreferences _prefs;
  VoidCallback? _onUnauthorized;
  late final Dio _dio;

  Dio get dio => _dio;

  void setUnauthorizedHandler(VoidCallback handler) {
    _onUnauthorized = handler;
  }

  String get currentBaseUrl {
    final saved = _prefs.getString(AppConstants.baseUrlKey);
    if (saved == null || saved.trim().isEmpty) {
      return AppConstants.defaultBaseUrl;
    }
    return normalizeBaseUrl(saved);
  }

  Future<void> updateBaseUrl(String rawUrl) async {
    final normalized = normalizeBaseUrl(rawUrl);
    await _prefs.setString(AppConstants.baseUrlKey, normalized);
    _dio.options.baseUrl = normalized;
  }

  Future<void> resetBaseUrl() async {
    await _prefs.remove(AppConstants.baseUrlKey);
    _dio.options.baseUrl = AppConstants.defaultBaseUrl;
  }

  static String normalizeBaseUrl(String raw) {
    var trimmed = raw.trim();
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Response<List<int>>> getBytes(
    String path, {
    Map<String, dynamic>? queryParameters,
    String acceptHeader = 'application/pdf',
  }) async {
    try {
      return await _dio.get<List<int>>(
        path,
        queryParameters: queryParameters,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {'Accept': acceptHeader},
          receiveTimeout: const Duration(seconds: 45),
        ),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Response<dynamic>> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Response<dynamic>> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Response<dynamic>> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
