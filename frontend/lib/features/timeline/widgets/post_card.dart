import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/models/post_model.dart';
import '../../posts/providers/like_provider.dart';
import '../../posts/providers/repost_provider.dart';
import '../../posts/presentation/dialogs/reply_dialog.dart';
import '../../posts/presentation/pages/post_detail_page.dart';
import '../providers/timeline_provider.dart';
import '../providers/discover_timeline_provider.dart';

class PostCard extends ConsumerWidget {
  final PostModel post;

  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final likeNotifier = ref.read(likeProvider.notifier);
    final repostNotifier = ref.read(repostProvider.notifier);

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => PostDetailPage(post: post)),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Colors.grey.shade200, width: 1),
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar - Clickable
            GestureDetector(
              onTap: () => context.push('/profile/${post.authorUsername}'),
              child: CircleAvatar(
                radius: 24,
                backgroundColor: Colors.grey.shade300,
                backgroundImage: post.authorAvatarUrl != null
                    ? NetworkImage(post.authorAvatarUrl!)
                    : null,
                child: post.authorAvatarUrl == null
                    ? Text(
                        post.authorDisplayName[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      )
                    : null,
              ),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              context.push('/profile/${post.authorUsername}'),
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  post.authorDisplayName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (post.authorIsVerified) ...[
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.verified,
                                  size: 16,
                                  color: Color(0xFF1DA1F2),
                                ),
                              ],
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '@${post.authorUsername}',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 15,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '· ${timeago.format(post.createdAt)}',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.more_horiz),
                        iconSize: 20,
                        color: Colors.grey.shade600,
                        onPressed: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Content
                  Text(
                    post.content,
                    style: const TextStyle(fontSize: 15, height: 1.4),
                  ),

                  // Media (if any)
                  if (post.mediaUrls != null && post.mediaUrls!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        post.mediaUrls!.first,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 200,
                            color: Colors.grey.shade200,
                            child: const Center(
                              child: Icon(Icons.broken_image, size: 48),
                            ),
                          );
                        },
                      ),
                    ),
                  ],

                  const SizedBox(height: 12),

                  // Actions
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _ActionButton(
                        icon: Icons.chat_bubble_outline,
                        count: post.repliesCount,
                        color: Colors.grey.shade600,
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) => ReplyDialog(parentPost: post),
                          );
                        },
                        stopPropagation: true,
                      ),
                      _ActionButton(
                        icon: Icons.repeat,
                        count: post.repostsCount,
                        color: Colors.grey.shade600,
                        onTap: () async {
                          // Toggle repost
                          final success = await repostNotifier.createRepost(
                            post.id,
                          );
                          if (success != null) {
                            // Update post in timeline providers
                            final updatedPost = post.copyWith(
                              repostsCount: post.repostsCount + 1,
                            );
                            ref
                                .read(timelineProvider.notifier)
                                .updatePost(updatedPost);
                            ref
                                .read(discoverTimelineProvider.notifier)
                                .updatePost(updatedPost);

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Post reposted!'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            }
                          } else {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    ref.read(repostProvider).error ??
                                        'Failed to repost',
                                  ),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                        stopPropagation: true,
                      ),
                      _ActionButton(
                        icon: post.isLikedByUser
                            ? Icons.favorite
                            : Icons.favorite_border,
                        count: post.likesCount,
                        color: post.isLikedByUser
                            ? Colors.pink
                            : Colors.grey.shade600,
                        onTap: () => likeNotifier.toggleLike(
                          post.id,
                          post.isLikedByUser,
                        ),
                      ),
                      _ActionButton(
                        icon: Icons.bar_chart,
                        count: post.viewsCount,
                        color: Colors.grey.shade600,
                        showCount: false,
                        onTap: () {},
                      ),
                      _ActionButton(
                        icon: Icons.share_outlined,
                        count: 0,
                        color: Colors.grey.shade600,
                        showCount: false,
                        onTap: () {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color color;
  final VoidCallback onTap;
  final bool showCount;
  final bool stopPropagation;

  const _ActionButton({
    required this.icon,
    required this.count,
    required this.color,
    required this.onTap,
    this.showCount = true,
    this.stopPropagation = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: stopPropagation ? onTap : null,
      child: InkWell(
        onTap: stopPropagation ? null : onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              Icon(icon, size: 18, color: color),
              if (showCount && count > 0) ...[
                const SizedBox(width: 4),
                Text(
                  _formatCount(count),
                  style: TextStyle(color: color, fontSize: 13),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }
}
