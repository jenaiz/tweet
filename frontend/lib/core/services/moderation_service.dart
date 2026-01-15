import 'dart:developer' as developer;
import 'package:dio/dio.dart';
import '../models/block_model.dart';
import '../models/mute_model.dart';
import '../models/report_model.dart';
import 'api_service.dart';

class ModerationService {
  final ApiService _apiService;

  ModerationService(this._apiService);

  // ==================== Block Operations ====================

  Future<void> blockUser(String userId) async {
    try {
      final url = '/moderation/block/$userId';
      print('🔴 MODERATION SERVICE - Blocking user');
      print('   userId: $userId');
      print('   URL: $url');
      print('   Full URL: ${_apiService.dio.options.baseUrl}$url');

      developer.log(
        'Blocking user: userId=$userId, URL=$url',
        name: 'ModerationService.blockUser',
      );

      final response = await _apiService.dio.post(url);

      print('✅ Block response: ${response.statusCode}');
      developer.log(
        'User blocked successfully: statusCode=${response.statusCode}, data=${response.data}',
        name: 'ModerationService.blockUser',
      );
    } on DioException catch (e) {
      print('❌ Block error: ${e.response?.statusCode} - ${e.message}');
      print('   URL attempted: ${e.requestOptions.uri}');
      print('   Response data: ${e.response?.data}');

      developer.log(
        'Error blocking user: statusCode=${e.response?.statusCode}, message=${e.message}, data=${e.response?.data}, requestUrl=${e.requestOptions.uri}',
        name: 'ModerationService.blockUser',
        error: e,
      );
      throw _handleError(e);
    }
  }

  Future<void> unblockUser(String userId) async {
    try {
      developer.log(
        'Unblocking user: $userId',
        name: 'ModerationService.unblockUser',
      );

      await _apiService.dio.delete('/moderation/block/$userId');

      developer.log(
        'User unblocked successfully',
        name: 'ModerationService.unblockUser',
      );
    } on DioException catch (e) {
      developer.log(
        'Error unblocking user',
        name: 'ModerationService.unblockUser',
        error: e,
      );
      throw _handleError(e);
    }
  }

  Future<BlockedUserListResponse> getBlockedUsers({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      developer.log(
        'Getting blocked users (page: $page, size: $pageSize)',
        name: 'ModerationService.getBlockedUsers',
      );

      final response = await _apiService.dio.get(
        '/moderation/blocks',
        queryParameters: {'page': page, 'page_size': pageSize},
      );

      return BlockedUserListResponse.fromJson(response.data);
    } on DioException catch (e) {
      developer.log(
        'Error getting blocked users',
        name: 'ModerationService.getBlockedUsers',
        error: e,
      );
      throw _handleError(e);
    }
  }

  // ==================== Mute Operations ====================

  Future<void> muteUser(String userId) async {
    try {
      final url = '/moderation/mute/$userId';
      developer.log(
        'Muting user: userId=$userId, URL=$url',
        name: 'ModerationService.muteUser',
      );

      final response = await _apiService.dio.post(url);

      developer.log(
        'User muted successfully: statusCode=${response.statusCode}, data=${response.data}',
        name: 'ModerationService.muteUser',
      );
    } on DioException catch (e) {
      developer.log(
        'Error muting user: statusCode=${e.response?.statusCode}, message=${e.message}, data=${e.response?.data}, requestUrl=${e.requestOptions.uri}',
        name: 'ModerationService.muteUser',
        error: e,
      );
      throw _handleError(e);
    }
  }

  Future<void> unmuteUser(String userId) async {
    try {
      developer.log(
        'Unmuting user: $userId',
        name: 'ModerationService.unmuteUser',
      );

      await _apiService.dio.delete('/moderation/mute/$userId');

      developer.log(
        'User unmuted successfully',
        name: 'ModerationService.unmuteUser',
      );
    } on DioException catch (e) {
      developer.log(
        'Error unmuting user',
        name: 'ModerationService.unmuteUser',
        error: e,
      );
      throw _handleError(e);
    }
  }

  Future<MutedUserListResponse> getMutedUsers({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      developer.log(
        'Getting muted users (page: $page, size: $pageSize)',
        name: 'ModerationService.getMutedUsers',
      );

      final response = await _apiService.dio.get(
        '/moderation/mutes',
        queryParameters: {'page': page, 'page_size': pageSize},
      );

      return MutedUserListResponse.fromJson(response.data);
    } on DioException catch (e) {
      developer.log(
        'Error getting muted users',
        name: 'ModerationService.getMutedUsers',
        error: e,
      );
      throw _handleError(e);
    }
  }

  // ==================== Report Operations ====================

  Future<ReportModel> createReport(ReportCreateRequest request) async {
    try {
      final url = '/moderation/reports';
      final payload = request.toJson();

      print('🔴 MODERATION SERVICE - Creating report');
      print('   URL: $url');
      print('   Payload: $payload');
      print('   Entity Type: ${request.reportedEntityType}');
      print('   Entity ID: ${request.reportedEntityId}');
      print('   Reason: ${request.reason}');

      developer.log(
        'Creating report: URL=$url, payload=$payload',
        name: 'ModerationService.createReport',
      );

      final response = await _apiService.dio.post(url, data: payload);

      print('✅ Report created: ${response.statusCode}');
      developer.log(
        'Report created successfully: statusCode=${response.statusCode}, data=${response.data}',
        name: 'ModerationService.createReport',
      );

      return ReportModel.fromJson(response.data);
    } on DioException catch (e) {
      print('❌ Report error: ${e.response?.statusCode} - ${e.message}');
      print('   URL attempted: ${e.requestOptions.uri}');
      print('   Response data: ${e.response?.data}');

      developer.log(
        'Error creating report: statusCode=${e.response?.statusCode}, message=${e.message}, data=${e.response?.data}, requestUrl=${e.requestOptions.uri}',
        name: 'ModerationService.createReport',
        error: e,
      );
      throw _handleError(e);
    }
  }

  Future<UserReportListResponse> getMyReports({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      developer.log(
        'Getting my reports (page: $page, size: $pageSize)',
        name: 'ModerationService.getMyReports',
      );

      final response = await _apiService.dio.get(
        '/moderation/reports',
        queryParameters: {'page': page, 'page_size': pageSize},
      );

      return UserReportListResponse.fromJson(response.data);
    } on DioException catch (e) {
      developer.log(
        'Error getting my reports',
        name: 'ModerationService.getMyReports',
        error: e,
      );
      throw _handleError(e);
    }
  }

  // ==================== Admin Moderation Operations ====================

  Future<ModerationReportListResponse> getAllReports({
    String? statusFilter,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      developer.log(
        'Getting all reports (status: $statusFilter, page: $page, size: $pageSize)',
        name: 'ModerationService.getAllReports',
      );

      final queryParams = <String, dynamic>{
        'page': page,
        'page_size': pageSize,
      };

      if (statusFilter != null) {
        queryParams['status'] = statusFilter;
      }

      final response = await _apiService.dio.get(
        '/moderation/admin/reports',
        queryParameters: queryParams,
      );

      return ModerationReportListResponse.fromJson(response.data);
    } on DioException catch (e) {
      developer.log(
        'Error getting all reports',
        name: 'ModerationService.getAllReports',
        error: e,
      );
      throw _handleError(e);
    }
  }

  Future<void> moderateReport({
    required String reportId,
    required ReportStatus status,
    String? moderatorNotes,
  }) async {
    try {
      developer.log(
        'Moderating report $reportId with status: ${status.toBackendString()}',
        name: 'ModerationService.moderateReport',
      );

      final data = <String, dynamic>{
        'status': status.toBackendString(),
        if (moderatorNotes != null && moderatorNotes.isNotEmpty)
          'moderator_notes': moderatorNotes,
      };

      await _apiService.dio.put(
        '/api/v1/moderation/admin/reports/$reportId',
        data: data,
      );

      developer.log(
        'Report moderated successfully',
        name: 'ModerationService.moderateReport',
      );
    } on DioException catch (e) {
      developer.log(
        'Error moderating report',
        name: 'ModerationService.moderateReport',
        error: e,
      );
      throw _handleError(e);
    }
  }

  // ==================== Error Handling ====================

  String _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      if (data is Map<String, dynamic>) {
        return data['detail'] ?? data['message'] ?? 'An error occurred';
      }
      return 'An error occurred: ${e.response!.statusCode}';
    } else if (e.type == DioExceptionType.connectionTimeout) {
      return 'Connection timeout. Please check your internet connection.';
    } else if (e.type == DioExceptionType.receiveTimeout) {
      return 'Server took too long to respond.';
    } else {
      return 'Network error. Please try again.';
    }
  }
}
