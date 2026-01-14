import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'api_service.dart';
import '../constants/api_constants.dart';

/// Service for uploading images to the backend
class ImageUploadService {
  final ApiService _apiService = ApiService();
  late final Dio _dio;
  late final String baseUrl;

  ImageUploadService() {
    _dio = _apiService.dio;
    baseUrl = ApiConstants.baseUrl;
  }

  /// Upload avatar image
  Future<String> uploadAvatar(File imageFile) async {
    return _uploadImage(imageFile, 'avatar');
  }

  /// Upload banner image
  Future<String> uploadBanner(File imageFile) async {
    return _uploadImage(imageFile, 'banner');
  }

  /// Upload post media image
  Future<String> uploadMedia(File imageFile) async {
    return _uploadImage(imageFile, 'media');
  }

  /// Generic method to upload image
  Future<String> _uploadImage(File imageFile, String endpoint) async {
    try {
      // Determine content type based on file extension
      final extension = imageFile.path.split('.').last.toLowerCase();
      final contentType = _getContentType(extension);

      // Create multipart file
      final fileName = imageFile.path.split('/').last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
          contentType: MediaType.parse(contentType),
        ),
      });

      // Upload
      final response = await _dio.post(
        '$baseUrl/api/v1/upload/$endpoint',
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );

      // Extract URL from response
      if (response.statusCode == 200 && response.data != null) {
        return response.data['url'] as String;
      } else {
        throw Exception('Failed to upload image: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.response?.data != null && e.response!.data is Map) {
        final message = e.response!.data['detail'] ?? 'Upload failed';
        throw Exception(message);
      }
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  /// Get MIME type based on file extension
  String _getContentType(String extension) {
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  /// Get full image URL (prepend base URL if needed)
  String getFullImageUrl(String relativeUrl) {
    if (relativeUrl.startsWith('http')) {
      return relativeUrl;
    }
    // Remove leading slash if present
    final path = relativeUrl.startsWith('/')
        ? relativeUrl.substring(1)
        : relativeUrl;
    return '$baseUrl/$path';
  }
}
