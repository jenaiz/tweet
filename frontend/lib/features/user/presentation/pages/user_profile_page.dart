import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../features/auth/providers/auth_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../providers/follow_provider.dart';
import '../../../timeline/widgets/post_card.dart';
import '../../../../shared/providers/theme_provider.dart';
import '../../../../core/services/moderation_service.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/models/report_model.dart';

class UserProfilePage extends ConsumerStatefulWidget {
  final String username;

  const UserProfilePage({super.key, required this.username});

  @override
  ConsumerState<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends ConsumerState<UserProfilePage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(userProfileProvider.notifier).loadUserProfile(widget.username);
    });

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref
          .read(userProfileProvider.notifier)
          .loadUserPosts(widget.username, loadMore: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(userProfileProvider);
    final currentUser = ref.watch(authProvider).user;
    final isOwnProfile = currentUser?.username == widget.username;

    return Scaffold(
      appBar: AppBar(
        title: Text(state.user?.username ?? widget.username),
        elevation: 0.5,
        actions: [
          if (isOwnProfile)
            IconButton(
              icon: Icon(_getThemeIcon(ref.watch(themeProvider).themeMode)),
              onPressed: () {
                ref.read(themeProvider.notifier).toggleTheme();
              },
              tooltip: _getThemeTooltip(ref.watch(themeProvider).themeMode),
            ),
          if (!isOwnProfile && state.user != null)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (value) {
                if (value == 'block') {
                  _showBlockDialog(context, state.user!);
                } else if (value == 'mute') {
                  _showMuteDialog(context, state.user!);
                } else if (value == 'report') {
                  _showReportUserDialog(context, state.user!);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'block',
                  child: Row(
                    children: [
                      const Icon(Icons.block, size: 20),
                      const SizedBox(width: 12),
                      Text('Block @${state.user!.username}'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'mute',
                  child: Row(
                    children: [
                      const Icon(Icons.volume_off, size: 20),
                      const SizedBox(width: 12),
                      Text('Mute @${state.user!.username}'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'report',
                  child: Row(
                    children: [
                      const Icon(Icons.flag, size: 20),
                      const SizedBox(width: 12),
                      Text('Report @${state.user!.username}'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: state.isLoading && state.user == null
          ? const Center(child: CircularProgressIndicator())
          : state.error != null && state.user == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${state.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => ref
                        .read(userProfileProvider.notifier)
                        .loadUserProfile(widget.username),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () =>
                  ref.read(userProfileProvider.notifier).refreshUserProfile(),
              child: CustomScrollView(
                controller: _scrollController,
                slivers: [
                  // Profile Header
                  SliverToBoxAdapter(
                    child: _buildProfileHeader(context, state, isOwnProfile),
                  ),

                  // Posts List
                  if (state.posts.isEmpty && state.isLoadingPosts)
                    const SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    )
                  else if (state.posts.isEmpty)
                    SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            children: [
                              Icon(
                                Icons.post_add,
                                size: 64,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No posts yet',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (index < state.posts.length) {
                            return PostCard(post: state.posts[index]);
                          } else if (state.isLoadingPosts) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                        childCount:
                            state.posts.length + (state.isLoadingPosts ? 1 : 0),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileHeader(
    BuildContext context,
    UserProfileState state,
    bool isOwnProfile,
  ) {
    // For own profile, use authProvider data (always fresh after edits)
    // For other profiles, use userProfileProvider data
    final currentUser = ref.watch(authProvider).user;
    final profile = isOwnProfile ? currentUser?.profile : state.user?.profile;
    final user = isOwnProfile ? currentUser : state.user;

    if (profile == null || user == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Banner
        Container(
          height: 150,
          width: double.infinity,
          color: Colors.grey.shade300,
          child: profile.bannerUrl != null
              ? Image.network(profile.bannerUrl!, fit: BoxFit.cover)
              : Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade400, Colors.blue.shade600],
                    ),
                  ),
                ),
        ),

        // Avatar and Follow Button
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar
                  Container(
                    transform: Matrix4.translationValues(0, -40, 0),
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: Theme.of(
                        context,
                      ).scaffoldBackgroundColor,
                      child: CircleAvatar(
                        radius: 36,
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest,
                        backgroundImage: profile.avatarUrl != null
                            ? NetworkImage(profile.avatarUrl!)
                            : null,
                        child: profile.avatarUrl == null
                            ? Text(
                                (profile.displayName ?? user.username)[0]
                                    .toUpperCase(),
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      Theme.of(context).brightness ==
                                          Brightness.light
                                      ? Colors.grey[800]
                                      : Colors.white,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),

                  // Follow Button (Edit Profile moved to Settings)
                  if (!isOwnProfile) _buildFollowButton(user.username, profile),
                ],
              ),

              // User Info
              const SizedBox(height: 8),
              Text(
                profile.displayName ?? user.username,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '@${user.username}',
                style: TextStyle(
                  fontSize: 15,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
              ),

              // Bio
              if (profile.bio != null) ...[
                const SizedBox(height: 12),
                Text(profile.bio!, style: const TextStyle(fontSize: 15)),
              ],

              // Location & Website
              if (profile.location != null || profile.website != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (profile.location != null) ...[
                      Icon(
                        Icons.location_on,
                        size: 16,
                        color: Theme.of(context).iconTheme.color,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        profile.location!,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                      ),
                      if (profile.website != null) const SizedBox(width: 16),
                    ],
                    if (profile.website != null) ...[
                      Icon(
                        Icons.link,
                        size: 16,
                        color: Theme.of(context).iconTheme.color,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        profile.website!,
                        style: const TextStyle(color: Color(0xFF1DA1F2)),
                      ),
                    ],
                  ],
                ),
              ],

              // Stats
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildStat(profile.followingCount, 'Following'),
                  const SizedBox(width: 20),
                  _buildStat(profile.followersCount, 'Followers'),
                ],
              ),

              const SizedBox(height: 16),
              Divider(height: 1, color: Theme.of(context).dividerColor),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFollowButton(String username, profile) {
    final isFollowing = profile.isFollowingUser;

    return ElevatedButton(
      onPressed: () {
        ref.read(followProvider.notifier).toggleFollow(username, isFollowing);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isFollowing
            ? Theme.of(context).colorScheme.surface
            : Theme.of(context).colorScheme.primary,
        foregroundColor: isFollowing
            ? Theme.of(context).textTheme.bodyLarge?.color
            : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: isFollowing
              ? BorderSide(color: Theme.of(context).dividerColor)
              : BorderSide.none,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      ),
      child: Text(
        isFollowing ? 'Following' : 'Follow',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStat(int count, String label) {
    return GestureDetector(
      onTap: () {
        // TODO: Navigate to followers/following list
      },
      child: RichText(
        text: TextSpan(
          style: TextStyle(
            fontSize: 15,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
          children: [
            TextSpan(
              text: '$count ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(
              text: label,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodySmall?.color,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getThemeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return Icons.brightness_auto;
      case ThemeMode.light:
        return Icons.light_mode_outlined;
      case ThemeMode.dark:
        return Icons.dark_mode_outlined;
    }
  }

  String _getThemeTooltip(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'System theme (tap for light)';
      case ThemeMode.light:
        return 'Light mode (tap for dark)';
      case ThemeMode.dark:
        return 'Dark mode (tap for system)';
    }
  }

  // ==================== Moderation Actions ====================

  void _showBlockDialog(BuildContext context, dynamic user) {
    developer.log(
      'Block dialog opened: userId=${user.id}, username=${user.username}, userType=${user.runtimeType}',
      name: 'UserProfilePage._showBlockDialog',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Block User'),
        content: Text('Are you sure you want to block @${user.username}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _blockUser(user.id, user.username);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Block'),
          ),
        ],
      ),
    );
  }

  Future<void> _blockUser(String userId, String username) async {
    try {
      print('🔴 BLOCK USER - userId: $userId, username: $username');
      developer.log(
        'Attempting to block user: userId=$userId, username=$username',
        name: 'UserProfilePage._blockUser',
      );

      final moderationService = ModerationService(ApiService());
      await moderationService.blockUser(userId);

      print('✅ BLOCK USER SUCCESS');
      developer.log(
        'User blocked successfully: $username',
        name: 'UserProfilePage._blockUser',
      );

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Blocked @$username')));
        // Navigate back after blocking
        Navigator.of(context).pop();
      }
    } catch (e, stackTrace) {
      developer.log(
        'Error blocking user: $e',
        name: 'UserProfilePage._blockUser',
        error: e,
        stackTrace: stackTrace,
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error blocking user: $e')));
      }
    }
  }

  void _showMuteDialog(BuildContext context, dynamic user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mute User'),
        content: Text('Are you sure you want to mute @${user.username}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _muteUser(user.id, user.username);
            },
            child: const Text('Mute'),
          ),
        ],
      ),
    );
  }

  Future<void> _muteUser(String userId, String username) async {
    try {
      developer.log(
        'Attempting to mute user: userId=$userId, username=$username',
        name: 'UserProfilePage._muteUser',
      );

      final moderationService = ModerationService(ApiService());
      await moderationService.muteUser(userId);

      developer.log(
        'User muted successfully: $username',
        name: 'UserProfilePage._muteUser',
      );

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Muted @$username')));
      }
    } catch (e, stackTrace) {
      developer.log(
        'Error muting user: $e',
        name: 'UserProfilePage._muteUser',
        error: e,
        stackTrace: stackTrace,
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error muting user: $e')));
      }
    }
  }

  void _showReportUserDialog(BuildContext context, dynamic user) {
    ReportReason? selectedReason;
    final additionalInfoController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Report @${user.username}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Select a reason:'),
                const SizedBox(height: 12),
                DropdownButtonFormField<ReportReason>(
                  value: selectedReason,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Choose reason',
                  ),
                  items: ReportReason.values.map((reason) {
                    return DropdownMenuItem(
                      value: reason,
                      child: Text(reason.displayName),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedReason = value;
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: additionalInfoController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Additional information (optional)',
                    hintText: 'Provide more details...',
                  ),
                  maxLines: 3,
                  maxLength: 1000,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: selectedReason == null
                  ? null
                  : () async {
                      Navigator.of(context).pop();
                      await _reportUser(
                        user.id,
                        user.username,
                        selectedReason!,
                        additionalInfoController.text,
                      );
                    },
              child: const Text('Report'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _reportUser(
    String userId,
    String username,
    ReportReason reason,
    String additionalInfo,
  ) async {
    try {
      developer.log(
        'Attempting to report user: userId=$userId, username=$username, reason=$reason',
        name: 'UserProfilePage._reportUser',
      );

      final moderationService = ModerationService(ApiService());
      final request = ReportCreateRequest(
        reportedEntityType: ReportEntityType.user,
        reportedEntityId: userId,
        reason: reason,
        additionalInfo: additionalInfo.isNotEmpty ? additionalInfo : null,
      );

      await moderationService.createReport(request);

      developer.log(
        'User reported successfully: $username',
        name: 'UserProfilePage._reportUser',
      );

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Reported @$username')));
      }
    } catch (e, stackTrace) {
      developer.log(
        'Error reporting user: $e',
        name: 'UserProfilePage._reportUser',
        error: e,
        stackTrace: stackTrace,
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error reporting user: $e')));
      }
    }
  }
}
