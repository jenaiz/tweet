import 'dart:io';
import 'dart:typed_data';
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
  Future<String> uploadAvatar(File imageFile, {Uint8List? bytes}) async {
    return _uploadImage(imageFile, 'avatar', bytes: bytes);
  }

  /// Upload banner image
  Future<String> uploadBanner(File imageFile, {Uint8List? bytes}) async {
    return _uploadImage(imageFile, 'banner', bytes: bytes);
  }

  /// Upload post media image
  Future<String> uploadMedia(File imageFile, {Uint8List? bytes}) async {
    return _uploadImage(imageFile, 'media', bytes: bytes);
  }

  /// Generic method to upload image
  Future<String> _uploadImage(
    File imageFile,
    String endpoint, {
    Uint8List? bytes,
  }) async {
    try {
      print('\n=== IMAGE UPLOAD START ===');
      print('Endpoint: $endpoint');
      print('File path: ${imageFile.path}');
      print(
        'Using bytes: ${bytes != null} (size: ${bytes?.length ?? 0} bytes)',
      );

      // Determine content type based on file extension
      final extension = imageFile.path.split('.').last.toLowerCase();
      final contentType = _getContentType(extension);
      print('Content type: $contentType');

      // Get file name
      final fileName = imageFile.path.split('/').last;
      print('File name: $fileName');

      // Create multipart file - use bytes if provided (for web/iOS), otherwise use file
      final MultipartFile multipartFile;
      if (bytes != null) {
        print('Creating MultipartFile from bytes');
        multipartFile = MultipartFile.fromBytes(
          bytes,
          filename: fileName,
          contentType: MediaType.parse(contentType),
        );
      } else {
        print('Creating MultipartFile from file path');
        multipartFile = await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
          contentType: MediaType.parse(contentType),
        );
      }

      final formData = FormData.fromMap({'file': multipartFile});
      final uploadUrl = '$baseUrl/upload/$endpoint';
      print('Upload URL: $uploadUrl');
      
      // Note: Authorization header is added by ApiService interceptor
      print('Checking for stored token...');
      final token = await _apiService.getToken();
      print('Token present: ${token != null}');
      if (token != null) {
        print('Token preview: ${token.substring(0, 20)}...');
      }

      // Upload
      print('Sending POST request...');
      final response = await _dio.post(
        uploadUrl,
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );

      print('Response status: ${response.statusCode}');
      print('Response data: ${response.data}');

      // Extract URL from response
      if (response.statusCode == 200 && response.data != null) {
        return response.data['url'] as String;
      } else {
        throw Exception('Failed to upload image: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      print('DioException during upload: ${e.type}');
      print('Status code: ${e.response?.statusCode}');
      print('Response data: ${e.response?.data}');
      print('Request URL: ${e.requestOptions.uri}');

      if (e.response?.data != null && e.response!.data is Map) {
        final message = e.response!.data['detail'] ?? 'Upload failed';
        throw Exception(message);
      } else if (e.response?.statusCode == 404) {
        throw Exception(
          'Upload endpoint not found. URL: ${e.requestOptions.uri}',
        );
      }
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      print('Unexpected error during upload: $e');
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
