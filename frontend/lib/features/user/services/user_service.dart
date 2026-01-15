import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:http_parser/http_parser.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/services/storage_service.dart';

class UserService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );
  final StorageService _storageService = StorageService();

  Future<String> uploadAvatar(File file, {Uint8List? bytes}) async {
    try {
      final token = await _storageService.getAccessToken();
      if (token == null) throw Exception('Not authenticated');

      final formData = FormData();

      if (kIsWeb && bytes != null) {
        formData.files.add(
          MapEntry(
            'file',
            MultipartFile.fromBytes(
              bytes,
              filename: 'avatar.jpg',
              contentType: MediaType('image', 'jpeg'),
            ),
          ),
        );
      } else {
        formData.files.add(
          MapEntry(
            'file',
            await MultipartFile.fromFile(
              file.path,
              filename: 'avatar.jpg',
              contentType: MediaType('image', 'jpeg'),
            ),
          ),
        );
      }

      final response = await _dio.post(
        '/users/me/avatar',
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        return response.data['avatar_url'];
      } else {
        throw Exception('Failed to upload avatar');
      }
    } catch (e) {
      print('Error uploading avatar: $e');
      rethrow;
    }
  }

  Future<String> uploadBanner(File file, {Uint8List? bytes}) async {
    try {
      final token = await _storageService.getAccessToken();
      if (token == null) throw Exception('Not authenticated');

      final formData = FormData();

      if (kIsWeb && bytes != null) {
        formData.files.add(
          MapEntry(
            'file',
            MultipartFile.fromBytes(
              bytes,
              filename: 'banner.jpg',
              contentType: MediaType('image', 'jpeg'),
            ),
          ),
        );
      } else {
        formData.files.add(
          MapEntry(
            'file',
            await MultipartFile.fromFile(
              file.path,
              filename: 'banner.jpg',
              contentType: MediaType('image', 'jpeg'),
            ),
          ),
        );
      }

      final response = await _dio.post(
        '/users/me/banner',
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        return response.data['banner_url'];
      } else {
        throw Exception('Failed to upload banner');
      }
    } catch (e) {
      print('Error uploading banner: $e');
      rethrow;
    }
  }

  Future<void> updateProfile({
    String? displayName,
    String? bio,
    String? location,
    String? website,
  }) async {
    try {
      final token = await _storageService.getAccessToken();
      if (token == null) throw Exception('Not authenticated');

      final data = <String, dynamic>{};
      if (displayName != null) data['display_name'] = displayName;
      if (bio != null) data['bio'] = bio;
      if (location != null) data['location'] = location;
      if (website != null) data['website'] = website;

      final response = await _dio.put(
        '/users/me',
        data: data,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to update profile');
      }
    } catch (e) {
      print('Error updating profile: $e');
      rethrow;
    }
  }
}
