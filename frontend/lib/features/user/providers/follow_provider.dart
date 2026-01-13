import 'dart:developer' as developer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'follow_service.dart';
import 'user_profile_provider.dart';

final followServiceProvider = Provider<FollowService>((ref) => FollowService());

final followProvider = NotifierProvider<FollowNotifier, void>(
  FollowNotifier.new,
);

class FollowNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> toggleFollow(String username, bool isCurrentlyFollowing) async {
    final followService = ref.read(followServiceProvider);
    final userProfileNotifier = ref.read(userProfileProvider.notifier);

    try {
      developer.log(
        'Toggling follow for @$username (currently following: $isCurrentlyFollowing)',
        name: 'FollowNotifier.toggleFollow',
      );

      // Optimistic update
      userProfileNotifier.updateFollowStatus(!isCurrentlyFollowing);

      // Make API call
      if (isCurrentlyFollowing) {
        await followService.unfollowUser(username);
      } else {
        await followService.followUser(username);
      }

      developer.log(
        'Follow toggled successfully',
        name: 'FollowNotifier.toggleFollow',
      );
    } catch (e, stackTrace) {
      developer.log(
        'Error toggling follow',
        name: 'FollowNotifier.toggleFollow',
        error: e,
        stackTrace: stackTrace,
      );

      // Revert optimistic update on error
      userProfileNotifier.updateFollowStatus(isCurrentlyFollowing);

      rethrow;
    }
  }
}
