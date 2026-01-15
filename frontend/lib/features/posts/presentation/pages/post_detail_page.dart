import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../core/models/post_model.dart';
import '../../providers/reply_provider.dart';
import '../../providers/like_provider.dart';
import '../../providers/repost_provider.dart';
import '../widgets/reply_bottom_sheet.dart';

class PostDetailPage extends ConsumerStatefulWidget {
  final PostModel post;

  const PostDetailPage({super.key, required this.post});

  @override
  ConsumerState<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends ConsumerState<PostDetailPage> {
  List<PostModel> _replies = [];
  bool _isLoadingReplies = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReplies();
  }

  Future<void> _loadReplies() async {
    setState(() {
      _isLoadingReplies = true;
      _error = null;
    });

    try {
      final response = await ref
          .read(replyProvider.notifier)
          .getReplies(postId: widget.post.id);
      setState(() {
        _replies = response.posts;
        _isLoadingReplies = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoadingReplies = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final likeNotifier = ref.read(likeProvider.notifier);
    final repostNotifier = ref.read(repostProvider.notifier);
    final repostState = ref.watch(repostProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Post'), elevation: 0),
      body: RefreshIndicator(
        onRefresh: _loadReplies,
        child: ListView(
          children: [
            // Main post
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Theme.of(context).dividerColor,
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Author info
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.push(
                          '/profile/${widget.post.authorUsername}',
                        ),
                        child: CircleAvatar(
                          radius: 24,
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                          backgroundImage: widget.post.authorAvatarUrl != null
                              ? NetworkImage(widget.post.authorAvatarUrl!)
                              : null,
                          child: widget.post.authorAvatarUrl == null
                              ? Text(
                                  widget.post.authorDisplayName[0]
                                      .toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 20,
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
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.post.authorDisplayName,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Theme.of(
                                  context,
                                ).textTheme.bodyLarge?.color,
                              ),
                            ),
                            Text(
                              '@${widget.post.authorUsername}',
                              style: TextStyle(
                                color: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.color,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Content
                  Text(
                    widget.post.content,
                    style: TextStyle(
                      fontSize: 20,
                      height: 1.5,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),

                  // Media
                  if (widget.post.mediaUrls != null &&
                      widget.post.mediaUrls!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Builder(
                        builder: (context) {
                          // Ensure URL is absolute
                          String imageUrl = widget.post.mediaUrls!.first;
                          if (!imageUrl.startsWith('http')) {
                            imageUrl = 'http://localhost:8000$imageUrl';
                          }
                          return Image.network(
                            imageUrl,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                height: 300,
                                color: Theme.of(
                                  context,
                                ).colorScheme.surfaceContainerHighest,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    value:
                                        loadingProgress.expectedTotalBytes !=
                                            null
                                        ? loadingProgress
                                                  .cumulativeBytesLoaded /
                                              loadingProgress
                                                  .expectedTotalBytes!
                                        : null,
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              print('Error loading image in detail: $imageUrl');
                              print('Error: $error');
                              return Container(
                                height: 300,
                                color: Theme.of(
                                  context,
                                ).colorScheme.surfaceContainerHighest,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.broken_image,
                                        size: 64,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Failed to load image',
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Timestamp
                  Text(
                    timeago.format(widget.post.createdAt),
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),

                  const SizedBox(height: 16),

                  // Stats
                  Row(
                    children: [
                      _StatItem(
                        count: widget.post.repliesCount,
                        label: 'Replies',
                      ),
                      const SizedBox(width: 20),
                      _StatItem(
                        count: widget.post.repostsCount,
                        label: 'Reposts',
                      ),
                      const SizedBox(width: 20),
                      _StatItem(count: widget.post.likesCount, label: 'Likes'),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Actions
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chat_bubble_outline),
                        color: Colors.grey.shade700,
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) =>
                                ReplyBottomSheet(parentPost: widget.post),
                          ).then((reply) {
                            if (reply != null) {
                              _loadReplies(); // Reload replies after creating one
                            }
                          });
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.repeat),
                        color: Colors.grey.shade700,
                        onPressed: () async {
                          final success = await repostNotifier.createRepost(
                            widget.post.id,
                          );
                          if (success != null) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Post reposted!'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            }
                          } else {
                            if (mounted) {
                              final errorMessage =
                                  repostState.error ?? 'Failed to repost';
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(errorMessage),
                                  backgroundColor: Colors.red,
                                  duration: const Duration(seconds: 3),
                                ),
                              );
                            }
                          }
                        },
                      ),
                      IconButton(
                        icon: Icon(
                          widget.post.isLikedByUser
                              ? Icons.favorite
                              : Icons.favorite_border,
                        ),
                        color: widget.post.isLikedByUser
                            ? Colors.pink
                            : Colors.grey.shade700,
                        onPressed: () => likeNotifier.toggleLike(
                          widget.post.id,
                          widget.post.isLikedByUser,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.share_outlined),
                        color: Colors.grey.shade700,
                        onPressed: () {},
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Replies section
            if (_isLoadingReplies)
              const Padding(
                padding: EdgeInsets.all(32.0),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.all(32.0),
                child: Center(
                  child: Column(
                    children: [
                      Text(
                        'Error: $_error',
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadReplies,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            else if (_replies.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32.0),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No replies yet',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Be the first to reply',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...replies.map((reply) => _ReplyCard(reply: reply)),
          ],
        ),
      ),
    );
  }

  List<PostModel> get replies => _replies;
}

class _StatItem extends StatelessWidget {
  final int count;
  final String label;

  const _StatItem({required this.count, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          count.toString(),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
        ),
      ],
    );
  }
}

class _ReplyCard extends ConsumerWidget {
  final PostModel reply;

  const _ReplyCard({required this.reply});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final likeNotifier = ref.read(likeProvider.notifier);

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => context.push('/profile/${reply.authorUsername}'),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.grey.shade300,
              backgroundImage: reply.authorAvatarUrl != null
                  ? NetworkImage(reply.authorAvatarUrl!)
                  : null,
              child: reply.authorAvatarUrl == null
                  ? Text(
                      reply.authorDisplayName[0].toUpperCase(),
                      style: const TextStyle(color: Colors.white),
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      reply.authorDisplayName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '@${reply.authorUsername}',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '· ${timeago.format(reply.createdAt)}',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(reply.content),
                const SizedBox(height: 8),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        reply.isLikedByUser
                            ? Icons.favorite
                            : Icons.favorite_border,
                        size: 18,
                      ),
                      color: reply.isLikedByUser
                          ? Colors.pink
                          : Colors.grey.shade600,
                      onPressed: () => likeNotifier.toggleLike(
                        reply.id,
                        reply.isLikedByUser,
                      ),
                    ),
                    if (reply.likesCount > 0)
                      Text(
                        reply.likesCount.toString(),
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
