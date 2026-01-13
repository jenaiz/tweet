import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:developer' as developer;

class StorageService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Token Management
  Future<void> saveAccessToken(String token) async {
    try {
      await _storage.write(key: 'access_token', value: token);
      developer.log(
        'Access token saved',
        name: 'StorageService.saveAccessToken',
      );
    } catch (e, stackTrace) {
      developer.log(
        'Failed to save access token',
        name: 'StorageService.saveAccessToken',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<String?> getAccessToken() async {
    try {
      final token = await _storage.read(key: 'access_token');
      developer.log(
        'Access token retrieved: ${token != null ? "exists" : "null"}',
        name: 'StorageService.getAccessToken',
      );
      return token;
    } catch (e, stackTrace) {
      developer.log(
        'Failed to get access token',
        name: 'StorageService.getAccessToken',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<void> saveRefreshToken(String token) async {
    try {
      await _storage.write(key: 'refresh_token', value: token);
      developer.log(
        'Refresh token saved',
        name: 'StorageService.saveRefreshToken',
      );
    } catch (e, stackTrace) {
      developer.log(
        'Failed to save refresh token',
        name: 'StorageService.saveRefreshToken',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<String?> getRefreshToken() async {
    try {
      final token = await _storage.read(key: 'refresh_token');
      developer.log(
        'Refresh token retrieved: ${token != null ? "exists" : "null"}',
        name: 'StorageService.getRefreshToken',
      );
      return token;
    } catch (e, stackTrace) {
      developer.log(
        'Failed to get refresh token',
        name: 'StorageService.getRefreshToken',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<void> deleteTokens() async {
    try {
      await _storage.delete(key: 'access_token');
      await _storage.delete(key: 'refresh_token');
      developer.log('Tokens deleted', name: 'StorageService.deleteTokens');
    } catch (e, stackTrace) {
      developer.log(
        'Failed to delete tokens',
        name: 'StorageService.deleteTokens',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  // User Data
  Future<void> saveUserId(String userId) async {
    try {
      await _storage.write(key: 'user_id', value: userId);
      developer.log(
        'User ID saved: $userId',
        name: 'StorageService.saveUserId',
      );
    } catch (e, stackTrace) {
      developer.log(
        'Failed to save user ID',
        name: 'StorageService.saveUserId',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<String?> getUserId() async {
    try {
      final userId = await _storage.read(key: 'user_id');
      developer.log(
        'User ID retrieved: ${userId ?? "null"}',
        name: 'StorageService.getUserId',
      );
      return userId;
    } catch (e, stackTrace) {
      developer.log(
        'Failed to get user ID',
        name: 'StorageService.getUserId',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<void> deleteUserId() async {
    try {
      await _storage.delete(key: 'user_id');
      developer.log('User ID deleted', name: 'StorageService.deleteUserId');
    } catch (e, stackTrace) {
      developer.log(
        'Failed to delete user ID',
        name: 'StorageService.deleteUserId',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  // Clear All
  Future<void> clearAll() async {
    try {
      await _storage.deleteAll();
      developer.log('All storage cleared', name: 'StorageService.clearAll');
    } catch (e, stackTrace) {
      developer.log(
        'Failed to clear storage',
        name: 'StorageService.clearAll',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}
