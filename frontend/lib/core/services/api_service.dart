import 'package:dio/dio.dart';
import 'dart:developer' as developer;
import '../constants/api_constants.dart';
import 'storage_service.dart';

class ApiService {
  late final Dio _dio;
  final StorageService _storageService = StorageService();

  // Expose dio instance for multipart uploads
  Dio get dio => _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Request Interceptor - Add token to headers
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          developer.log(
            'Request: ${options.method} ${options.path}',
            name: 'ApiService.onRequest',
          );
          developer.log(
            'Request data: ${options.data}',
            name: 'ApiService.onRequest',
          );

          final token = await _storageService.getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
            developer.log(
              'Added auth token to request',
              name: 'ApiService.onRequest',
            );
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          developer.log(
            'Response: ${response.statusCode} ${response.requestOptions.path}',
            name: 'ApiService.onResponse',
          );
          developer.log(
            'Response data: ${response.data}',
            name: 'ApiService.onResponse',
          );
          return handler.next(response);
        },
        onError: (error, handler) async {
          developer.log(
            'Error: ${error.response?.statusCode} ${error.requestOptions.path}',
            name: 'ApiService.onError',
            error: error,
          );
          developer.log(
            'Error response: ${error.response?.data}',
            name: 'ApiService.onError',
          );

          // Handle token refresh on 401
          if (error.response?.statusCode == 401) {
            developer.log(
              'Attempting token refresh',
              name: 'ApiService.onError',
            );

            try {
              final refreshToken = await _storageService.getRefreshToken();
              if (refreshToken != null) {
                final response = await _dio.post(
                  ApiConstants.refreshToken,
                  data: {'refresh_token': refreshToken},
                );

                if (response.statusCode == 200) {
                  final newAccessToken = response.data['access_token'];
                  await _storageService.saveAccessToken(newAccessToken);

                  developer.log(
                    'Token refreshed, retrying request',
                    name: 'ApiService.onError',
                  );

                  // Retry original request
                  error.requestOptions.headers['Authorization'] =
                      'Bearer $newAccessToken';
                  return handler.resolve(
                    await _dio.fetch(error.requestOptions),
                  );
                }
              }
            } catch (e, stackTrace) {
              developer.log(
                'Token refresh failed',
                name: 'ApiService.onError',
                error: e,
                stackTrace: stackTrace,
              );
              // Token refresh failed, logout user
              await _storageService.clearAll();
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  // Generic Methods
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get(path, queryParameters: queryParameters);
    } catch (e, stackTrace) {
      developer.log(
        'GET request failed',
        name: 'ApiService.get',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
      );
    } catch (e, stackTrace) {
      developer.log(
        'POST request failed',
        name: 'ApiService.post',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.put(path, data: data, queryParameters: queryParameters);
    } catch (e, stackTrace) {
      developer.log(
        'PUT request failed',
        name: 'ApiService.put',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<Response> delete(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.delete(path, queryParameters: queryParameters);
    } catch (e, stackTrace) {
      developer.log(
        'DELETE request failed',
        name: 'ApiService.delete',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  // Token getter for debugging
  Future<String?> getToken() async {
    return await _storageService.getAccessToken();
  }
}
