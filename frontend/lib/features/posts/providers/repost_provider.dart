import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:developer' as developer;

import 'repost_service.dart';
import '../../../core/models/post_model.dart';

/// State for repost operations
class RepostState {
  final bool isLoading;
  final String? error;

  RepostState({this.isLoading = false, this.error});

  RepostState copyWith({bool? isLoading, String? error}) {
    return RepostState(isLoading: isLoading ?? this.isLoading, error: error);
  }
}

/// Notifier for repost operations
class RepostNotifier extends Notifier<RepostState> {
  final RepostService _repostService = RepostService();

  @override
  RepostState build() {
    return RepostState();
  }

  /// Create a repost (retweet)
  Future<PostModel?> createRepost(String postId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      developer.log(
        'Creating repost for post: $postId',
        name: 'RepostNotifier.createRepost',
      );

      final repost = await _repostService.createRepost(postId);

      state = state.copyWith(isLoading: false);

      developer.log(
        'Repost created successfully: ${repost.id}',
        name: 'RepostNotifier.createRepost',
      );

      return repost;
    } catch (e, stackTrace) {
      developer.log(
        'Failed to create repost',
        name: 'RepostNotifier.createRepost',
        error: e,
        stackTrace: stackTrace,
      );

      state = state.copyWith(isLoading: false, error: e.toString());

      return null;
    }
  }

  /// Delete a repost (undo retweet)
  Future<bool> deleteRepost(String postId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      developer.log(
        'Deleting repost for post: $postId',
        name: 'RepostNotifier.deleteRepost',
      );

      await _repostService.deleteRepost(postId);

      state = state.copyWith(isLoading: false);

      developer.log(
        'Repost deleted successfully',
        name: 'RepostNotifier.deleteRepost',
      );

      return true;
    } catch (e, stackTrace) {
      developer.log(
        'Failed to delete repost',
        name: 'RepostNotifier.deleteRepost',
        error: e,
        stackTrace: stackTrace,
      );

      state = state.copyWith(isLoading: false, error: e.toString());

      return false;
    }
  }

  /// Clear error state
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Provider for repost operations
final repostProvider = NotifierProvider<RepostNotifier, RepostState>(
  RepostNotifier.new,
);
