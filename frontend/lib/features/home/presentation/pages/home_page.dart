import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../timeline/providers/timeline_provider.dart';
import '../../../timeline/providers/discover_timeline_provider.dart';
import '../../../timeline/widgets/post_card.dart';
import '../../../notifications/providers/notifications_provider.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Timer? _notificationPollTimer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Load unread notification count
    Future.microtask(
      () => ref.read(notificationsProvider.notifier).updateUnreadCount(),
    );
    // Poll for new notifications every 15 seconds
    _notificationPollTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) {
        ref.read(notificationsProvider.notifier).updateUnreadCount();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _notificationPollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Home',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(12.0),
          child: GestureDetector(
            onTap: () {
              final username = authState.user?.username;
              if (username != null) {
                context.push('/profile/$username');
              }
            },
            child: CircleAvatar(
              backgroundColor: Colors.grey.shade300,
              child: Text(
                authState.user?.profile?.displayName?[0].toUpperCase() ?? 'U',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ),
        actions: [
          // Search icon
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {
              context.push('/search');
            },
          ),
          // Notifications icon with badge
          _buildNotificationsIcon(),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.black,
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF1DA1F2),
          indicatorWeight: 3,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
          tabs: const [
            Tab(text: 'For You'),
            Tab(text: 'Following'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildDiscoverTimeline(), _buildFollowingTimeline()],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push('/create-post');
        },
        backgroundColor: const Color(0xFF1DA1F2),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildDiscoverTimeline() {
    final discoverState = ref.watch(discoverTimelineProvider);

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(discoverTimelineProvider.notifier).refresh();
      },
      child: discoverState.isLoading && discoverState.posts.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : discoverState.error != null && discoverState.posts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Error: ${discoverState.error}',
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      ref.read(discoverTimelineProvider.notifier).refresh();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : discoverState.posts.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.explore, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No posts to discover yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount:
                  discoverState.posts.length + (discoverState.hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == discoverState.posts.length) {
                  // Load more indicator
                  if (discoverState.isLoadingMore) {
                    return const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  } else if (discoverState.hasMore) {
                    // Trigger load more
                    Future.microtask(() {
                      ref.read(discoverTimelineProvider.notifier).loadMore();
                    });
                    return const SizedBox.shrink();
                  }
                  return const SizedBox.shrink();
                }

                final post = discoverState.posts[index];
                return PostCard(post: post);
              },
            ),
    );
  }

  Widget _buildFollowingTimeline() {
    final timelineState = ref.watch(timelineProvider);

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(timelineProvider.notifier).refresh();
      },
      child: timelineState.isLoading && timelineState.posts.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : timelineState.error != null && timelineState.posts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Error: ${timelineState.error}',
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      ref.read(timelineProvider.notifier).refresh();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : timelineState.posts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.inbox, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'No posts yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Follow some users to see their posts here',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      _tabController.animateTo(0);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1DA1F2),
                    ),
                    child: const Text('Discover Users'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount:
                  timelineState.posts.length + (timelineState.hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == timelineState.posts.length) {
                  // Load more indicator
                  if (timelineState.isLoadingMore) {
                    return const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  } else if (timelineState.hasMore) {
                    // Trigger load more
                    Future.microtask(() {
                      ref.read(timelineProvider.notifier).loadMore();
                    });
                    return const SizedBox.shrink();
                  }
                  return const SizedBox.shrink();
                }

                final post = timelineState.posts[index];
                return PostCard(post: post);
              },
            ),
    );
  }

  Widget _buildNotificationsIcon() {
    final notificationsState = ref.watch(notificationsProvider);
    final unreadCount = notificationsState.unreadCount;

    return Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.notifications, color: Colors.black),
          onPressed: () {
            context.push('/notifications');
          },
        ),
        if (unreadCount > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              child: Text(
                unreadCount > 99 ? '99+' : unreadCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}
