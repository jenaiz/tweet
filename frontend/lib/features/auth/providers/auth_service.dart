import 'package:dio/dio.dart';
import 'dart:developer' as developer;
import '../../../core/constants/api_constants.dart';
import '../../../core/models/auth_response.dart';
import '../../../core/models/user_model.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  // Register
  Future<AuthResponse> register({
    required String email,
    required String username,
    required String password,
  }) async {
    try {
      developer.log(
        'Starting registration',
        name: 'AuthService.register',
        error: null,
      );

      // Register the user
      final registerResponse = await _apiService.post(
        ApiConstants.register,
        data: {'email': email, 'username': username, 'password': password},
      );

      developer.log(
        'Registration successful: ${registerResponse.data}',
        name: 'AuthService.register',
      );

      // Auto-login after registration
      developer.log(
        'Auto-login after registration',
        name: 'AuthService.register',
      );
      return await login(username: email, password: password);
    } on DioException catch (e) {
      developer.log(
        'Registration failed',
        name: 'AuthService.register',
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleError(e);
    } catch (e, stackTrace) {
      developer.log(
        'Unexpected error during registration',
        name: 'AuthService.register',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  // Login
  Future<AuthResponse> login({
    required String username,
    required String password,
  }) async {
    try {
      developer.log(
        'Starting login for email: $username',
        name: 'AuthService.login',
      );

      // First, login to get tokens
      final loginResponse = await _apiService.post(
        ApiConstants.login,
        data: {'email': username, 'password': password},
      );

      developer.log('Login successful, got tokens', name: 'AuthService.login');

      final accessToken = loginResponse.data['access_token'];
      final refreshToken = loginResponse.data['refresh_token'];
      final tokenType = loginResponse.data['token_type'];

      // Save tokens temporarily
      await _storageService.saveAccessToken(accessToken);
      await _storageService.saveRefreshToken(refreshToken);

      developer.log(
        'Tokens saved, fetching user info',
        name: 'AuthService.login',
      );

      // Get user info
      final userResponse = await _apiService.get(ApiConstants.me);

      developer.log(
        'User info received: ${userResponse.data}',
        name: 'AuthService.login',
      );

      final user = UserModel.fromJson(userResponse.data);

      // Save user ID
      await _storageService.saveUserId(user.id);

      developer.log(
        'Login complete for user: ${user.username}',
        name: 'AuthService.login',
      );

      return AuthResponse(
        accessToken: accessToken,
        refreshToken: refreshToken,
        tokenType: tokenType,
        user: user,
      );
    } on DioException catch (e) {
      developer.log(
        'Login failed with DioException',
        name: 'AuthService.login',
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleError(e);
    } catch (e, stackTrace) {
      developer.log(
        'Unexpected error during login',
        name: 'AuthService.login',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  // Get Current User
  Future<UserModel> getCurrentUser() async {
    try {
      print('getCurrentUser - Calling ${ApiConstants.me}');
      final response = await _apiService.get(ApiConstants.me);
      print('getCurrentUser - Response status: ${response.statusCode}');
      print('getCurrentUser - Response data: ${response.data}');
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      print('getCurrentUser - Error: ${e.message}');
      print('getCurrentUser - Status code: ${e.response?.statusCode}');
      throw _handleError(e);
    }
  }

  // Refresh Token
  Future<AuthResponse> refreshToken() async {
    try {
      final refreshToken = await _storageService.getRefreshToken();
      if (refreshToken == null) {
        throw Exception('No refresh token found');
      }

      final response = await _apiService.post(
        ApiConstants.refreshToken,
        data: {'refresh_token': refreshToken},
      );

      final accessToken = response.data['access_token'];
      final newRefreshToken = response.data['refresh_token'];

      await _storageService.saveAccessToken(accessToken);
      await _storageService.saveRefreshToken(newRefreshToken);

      // Get user info
      final userResponse = await _apiService.get(ApiConstants.me);
      final user = UserModel.fromJson(userResponse.data);

      return AuthResponse(
        accessToken: accessToken,
        refreshToken: newRefreshToken,
        tokenType: 'bearer',
        user: user,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Logout
  Future<void> logout() async {
    await _storageService.clearAll();
  }

  // Social Login (Google, Apple, etc.)
  Future<AuthResponse> socialLogin({
    required String provider,
    required String idToken,
  }) async {
    try {
      developer.log(
        'Starting social login with provider: $provider',
        name: 'AuthService.socialLogin',
      );

      // Send token to backend
      final loginResponse = await _apiService.post(
        '/auth/social',
        data: {
          'provider': provider,
          'token': idToken,
        },
      );

      developer.log(
        'Social login successful',
        name: 'AuthService.socialLogin',
      );

      final accessToken = loginResponse.data['access_token'];
      final refreshToken = loginResponse.data['refresh_token'];
      final tokenType = loginResponse.data['token_type'];

      // Save tokens
      await _storageService.saveAccessToken(accessToken);
      await _storageService.saveRefreshToken(refreshToken);

      developer.log(
        'Tokens saved, fetching user info',
        name: 'AuthService.socialLogin',
      );

      // Get user info
      final userResponse = await _apiService.get(ApiConstants.me);
      final user = UserModel.fromJson(userResponse.data);

      // Save user ID
      await _storageService.saveUserId(user.id);

      developer.log(
        'Social login complete for user: ${user.username}',
        name: 'AuthService.socialLogin',
      );

      return AuthResponse(
        accessToken: accessToken,
        refreshToken: refreshToken,
        tokenType: tokenType,
        user: user,
      );
    } on DioException catch (e) {
      developer.log(
        'Social login failed',
        name: 'AuthService.socialLogin',
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleError(e);
    } catch (e, stackTrace) {
      developer.log(
        'Unexpected error during social login',
        name: 'AuthService.socialLogin',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  // Get connected social accounts
  Future<List<Map<String, dynamic>>> getConnectedAccounts() async {
    try {
      final response = await _apiService.get('/auth/social/connections');
      return List<Map<String, dynamic>>.from(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Unlink social account
  Future<void> unlinkSocialAccount(String provider) async {
    try {
      await _apiService.delete(
        '/auth/social/unlink',
        queryParameters: {'provider': provider},
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final token = await _storageService.getAccessToken();
    return token != null;
  }

  // Handle errors
  String _handleError(DioException error) {
    developer.log(
      'Handling DioException',
      name: 'AuthService._handleError',
      error: error,
    );

    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final data = error.response!.data;

      developer.log(
        'Response error - Status: $statusCode, Data: $data',
        name: 'AuthService._handleError',
      );

      if (data is Map && data.containsKey('detail')) {
        final detail = data['detail'];
        if (detail is List) {
          // Validation errors from FastAPI
          final errors = detail.map((e) => e['msg'] ?? e.toString()).join(', ');
          return 'Validation error: $errors';
        }
        return detail.toString();
      }
      return 'Error: ${error.response!.statusCode}';
    }

    developer.log(
      'Network error',
      name: 'AuthService._handleError',
      error: error,
    );
    return 'Network error. Please check your connection.';
  }
}
