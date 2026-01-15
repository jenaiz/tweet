import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:developer' as developer;
import 'dart:convert';
import 'package:jwt_decode/jwt_decode.dart';
import 'package:hive_flutter/hive_flutter.dart';

class StorageService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const String _userCacheBoxName = 'user_cache';
  static const String _timelineCacheBoxName = 'timeline_cache';

  static bool _initialized = false;

  // Initialize Hive (call this once in main.dart)
  static Future<void> init() async {
    if (_initialized) return;

    try {
      await Hive.initFlutter();
      _initialized = true;
      developer.log('Hive initialized', name: 'StorageService.init');
    } catch (e, stackTrace) {
      developer.log(
        'Failed to initialize Hive',
        name: 'StorageService.init',
        error: e,
        stackTrace: stackTrace,
      );
      // Don't rethrow - app can still work without cache
    }
  }

  // Get or open box lazily
  Future<Box?> _getBox(String boxName) async {
    if (!_initialized) {
      developer.log(
        'Hive not initialized, skipping cache operation',
        name: 'StorageService._getBox',
      );
      return null;
    }

    try {
      if (Hive.isBoxOpen(boxName)) {
        return Hive.box(boxName);
      } else {
        return await Hive.openBox(boxName);
      }
    } catch (e, stackTrace) {
      developer.log(
        'Failed to open box: $boxName',
        name: 'StorageService._getBox',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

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

  // Token Expiration Check
  Future<bool> isTokenExpired() async {
    try {
      final token = await getAccessToken();
      if (token == null) {
        developer.log(
          'No token found, considering expired',
          name: 'StorageService.isTokenExpired',
        );
        return true;
      }

      final isExpired = Jwt.isExpired(token);
      developer.log(
        'Token expired: $isExpired',
        name: 'StorageService.isTokenExpired',
      );
      return isExpired;
    } catch (e, stackTrace) {
      developer.log(
        'Error checking token expiration, considering expired',
        name: 'StorageService.isTokenExpired',
        error: e,
        stackTrace: stackTrace,
      );
      return true; // If we can't verify, consider it expired for safety
    }
  }

  // User Cache Management
  Future<void> saveUserCache(Map<String, dynamic> userData) async {
    try {
      final box = await _getBox(_userCacheBoxName);
      if (box == null) {
        developer.log(
          'Box not available, skipping user cache save',
          name: 'StorageService.saveUserCache',
        );
        return;
      }
      await box.put('user_data', jsonEncode(userData));
      developer.log(
        'User cache saved: ${userData['username']}',
        name: 'StorageService.saveUserCache',
      );
    } catch (e, stackTrace) {
      developer.log(
        'Failed to save user cache',
        name: 'StorageService.saveUserCache',
        error: e,
        stackTrace: stackTrace,
      );
      // Don't rethrow - cache failure shouldn't break the app
    }
  }

  Future<Map<String, dynamic>?> getUserCache() async {
    try {
      final box = await _getBox(_userCacheBoxName);
      if (box == null) {
        developer.log(
          'Box not available, no user cache',
          name: 'StorageService.getUserCache',
        );
        return null;
      }
      final userDataString = box.get('user_data') as String?;
      if (userDataString == null) {
        developer.log(
          'No user cache found',
          name: 'StorageService.getUserCache',
        );
        return null;
      }

      final userData = jsonDecode(userDataString) as Map<String, dynamic>;
      developer.log(
        'User cache retrieved: ${userData['username']}',
        name: 'StorageService.getUserCache',
      );
      return userData;
    } catch (e, stackTrace) {
      developer.log(
        'Failed to get user cache',
        name: 'StorageService.getUserCache',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<void> deleteUserCache() async {
    try {
      final box = await _getBox(_userCacheBoxName);
      if (box == null) {
        developer.log(
          'Box not available, skipping user cache delete',
          name: 'StorageService.deleteUserCache',
        );
        return;
      }
      await box.delete('user_data');
      developer.log(
        'User cache deleted',
        name: 'StorageService.deleteUserCache',
      );
    } catch (e, stackTrace) {
      developer.log(
        'Failed to delete user cache',
        name: 'StorageService.deleteUserCache',
        error: e,
        stackTrace: stackTrace,
      );
      // Don't rethrow - cache failure shouldn't break the app
    }
  }

  // Timeline Cache Management
  Future<void> saveTimelinePosts(
    String timelineKey,
    List<Map<String, dynamic>> posts,
  ) async {
    try {
      final box = await _getBox(_timelineCacheBoxName);
      if (box == null) {
        developer.log(
          'Box not available, skipping timeline cache save',
          name: 'StorageService.saveTimelinePosts',
        );
        return;
      }
      // Only cache last 100 posts to avoid excessive storage
      final postsToCache = posts.take(100).toList();
      await box.put(timelineKey, jsonEncode(postsToCache));
      developer.log(
        'Timeline cache saved: $timelineKey (${postsToCache.length} posts)',
        name: 'StorageService.saveTimelinePosts',
      );
    } catch (e, stackTrace) {
      developer.log(
        'Failed to save timeline cache',
        name: 'StorageService.saveTimelinePosts',
        error: e,
        stackTrace: stackTrace,
      );
      // Don't rethrow - timeline cache failure shouldn't break the app
    }
  }

  Future<List<Map<String, dynamic>>?> getTimelinePosts(
    String timelineKey,
  ) async {
    try {
      final box = await _getBox(_timelineCacheBoxName);
      if (box == null) {
        developer.log(
          'Box not available, no timeline cache',
          name: 'StorageService.getTimelinePosts',
        );
        return null;
      }
      final postsString = box.get(timelineKey) as String?;
      if (postsString == null) {
        developer.log(
          'No timeline cache found: $timelineKey',
          name: 'StorageService.getTimelinePosts',
        );
        return null;
      }

      final postsList = jsonDecode(postsString) as List<dynamic>;
      final posts = postsList.map((e) => e as Map<String, dynamic>).toList();
      developer.log(
        'Timeline cache retrieved: $timelineKey (${posts.length} posts)',
        name: 'StorageService.getTimelinePosts',
      );
      return posts;
    } catch (e, stackTrace) {
      developer.log(
        'Failed to get timeline cache',
        name: 'StorageService.getTimelinePosts',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<void> clearTimelineCache() async {
    try {
      final box = await _getBox(_timelineCacheBoxName);
      if (box == null) {
        developer.log(
          'Box not available, skipping timeline cache clear',
          name: 'StorageService.clearTimelineCache',
        );
        return;
      }
      await box.clear();
      developer.log(
        'Timeline cache cleared',
        name: 'StorageService.clearTimelineCache',
      );
    } catch (e, stackTrace) {
      developer.log(
        'Failed to clear timeline cache',
        name: 'StorageService.clearTimelineCache',
        error: e,
        stackTrace: stackTrace,
      );
      // Don't rethrow - cache failure shouldn't break the app
    }
  }
}
