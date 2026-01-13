import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../timeline/widgets/post_card.dart';
import '../../providers/hashtag_provider.dart';

class HashtagPage extends ConsumerStatefulWidget {
  final String hashtag;

  const HashtagPage({super.key, required this.hashtag});

  @override
  ConsumerState<HashtagPage> createState() => _HashtagPageState();
}

class _HashtagPageState extends ConsumerState<HashtagPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // Load initial posts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(hashtagPostsProvider.notifier).loadHashtagPosts(widget.hashtag);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(hashtagPostsProvider.notifier).loadHashtagPosts(widget.hashtag);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(hashtagPostsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '#${widget.hashtag}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref
              .read(hashtagPostsProvider.notifier)
              .refresh(widget.hashtag);
        },
        child: _buildBody(state),
      ),
    );
  }

  Widget _buildBody(HashtagPostsState state) {
    if (state.error != null && state.posts.isEmpty) {
      return _buildErrorView(state.error!);
    }

    if (state.isLoading && state.posts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.posts.isEmpty) {
      return _buildEmptyView();
    }

    return ListView.builder(
      controller: _scrollController,
      itemCount: state.posts.length + (state.hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == state.posts.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(),
            ),
          );
        }

        return PostCard(post: state.posts[index]);
      },
    );
  }

  Widget _buildErrorView(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'Error loading posts',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => ref
                .read(hashtagPostsProvider.notifier)
                .refresh(widget.hashtag),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.tag, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'No posts found',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Be the first to post with #${widget.hashtag}',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}
