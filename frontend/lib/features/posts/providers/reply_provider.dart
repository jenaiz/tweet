import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:developer' as developer;
import '../../../core/models/post_model.dart';
import 'reply_service.dart';

// Reply State
class ReplyState {
  final bool isLoading;
  final String? error;

  ReplyState({this.isLoading = false, this.error});

  ReplyState copyWith({bool? isLoading, String? error}) {
    return ReplyState(isLoading: isLoading ?? this.isLoading, error: error);
  }
}

// Reply Notifier
class ReplyNotifier extends Notifier<ReplyState> {
  final ReplyService _replyService = ReplyService();

  @override
  ReplyState build() {
    return ReplyState();
  }

  /// Create a reply to a post
  Future<PostModel> createReply({
    required String postId,
    required String content,
    List<String>? mediaUrls,
  }) async {
    developer.log(
      'Creating reply to post: $postId',
      name: 'ReplyNotifier.createReply',
    );

    state = state.copyWith(isLoading: true, error: null);

    try {
      final reply = await _replyService.createReply(
        postId: postId,
        content: content,
        mediaUrls: mediaUrls,
      );

      developer.log(
        'Reply created successfully: ${reply.id}',
        name: 'ReplyNotifier.createReply',
      );

      state = state.copyWith(isLoading: false);
      return reply;
    } catch (e, stackTrace) {
      developer.log(
        'Failed to create reply',
        name: 'ReplyNotifier.createReply',
        error: e,
        stackTrace: stackTrace,
      );

      state = state.copyWith(isLoading: false, error: e.toString());

      rethrow;
    }
  }

  /// Get replies for a post
  Future<PostListResponse> getReplies({
    required String postId,
    int page = 1,
    int pageSize = 20,
  }) async {
    developer.log(
      'Getting replies for post: $postId',
      name: 'ReplyNotifier.getReplies',
    );

    try {
      final response = await _replyService.getReplies(
        postId: postId,
        page: page,
        pageSize: pageSize,
      );

      developer.log(
        'Retrieved ${response.posts.length} replies',
        name: 'ReplyNotifier.getReplies',
      );

      return response;
    } catch (e, stackTrace) {
      developer.log(
        'Failed to get replies',
        name: 'ReplyNotifier.getReplies',
        error: e,
        stackTrace: stackTrace,
      );

      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }
}

// Provider
final replyProvider = NotifierProvider<ReplyNotifier, ReplyState>(
  ReplyNotifier.new,
);
