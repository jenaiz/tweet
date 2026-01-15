import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../timeline/providers/timeline_provider.dart';
import '../../../timeline/providers/discover_timeline_provider.dart';
import '../../../timeline/widgets/post_card.dart';

/// Home page showing timeline tabs (For You / Following)
/// Used within MainScaffold with bottom navigation
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isOffline = authState.isOffline;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            // Find the parent scaffold (MainScaffold) and open its drawer
            final scaffoldState = context
                .findAncestorStateOfType<ScaffoldState>();
            if (scaffoldState?.hasDrawer == true) {
              scaffoldState!.openDrawer();
            }
          },
        ),
        title: const Text(
          'Home',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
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
      body: Column(
        children: [
          // Retry button when offline
          if (isOffline)
            Container(
              width: double.infinity,
              color: Colors.orange.shade100,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.refresh, size: 18, color: Colors.orange),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () async {
                      // Refresh auth status and timeline
                      await ref.read(authProvider.notifier).checkAuthStatus();
                      // Refresh current timeline
                      if (_tabController.index == 0) {
                        ref.invalidate(discoverTimelineProvider);
                      } else {
                        ref.invalidate(timelineProvider);
                      }
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Tap to refresh',
                      style: TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          // Timeline tabs
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildDiscoverTimeline(), _buildFollowingTimeline()],
            ),
          ),
        ],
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
}
