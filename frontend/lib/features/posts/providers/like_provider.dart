import 'dart:developer' as developer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/api_service.dart';
import '../../timeline/providers/timeline_provider.dart';
import 'like_service.dart';

final likeServiceProvider = Provider<LikeService>((ref) {
  return LikeService(ApiService());
});

final likeProvider = NotifierProvider<LikeNotifier, void>(LikeNotifier.new);

class LikeNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> toggleLike(String postId, bool isCurrentlyLiked) async {
    final likeService = ref.read(likeServiceProvider);
    final timelineNotifier = ref.read(timelineProvider.notifier);

    try {
      developer.log(
        'LikeNotifier: Toggling like for post $postId (currently liked: $isCurrentlyLiked)',
      );

      // Optimistic update
      timelineNotifier.updatePostLike(postId, !isCurrentlyLiked);

      // Make API call
      if (isCurrentlyLiked) {
        await likeService.unlikePost(postId);
      } else {
        await likeService.likePost(postId);
      }

      developer.log('LikeNotifier: Like toggled successfully');
    } catch (e) {
      developer.log('LikeNotifier: Error toggling like: $e');

      // Revert optimistic update on error
      timelineNotifier.updatePostLike(postId, isCurrentlyLiked);

      rethrow;
    }
  }
}
