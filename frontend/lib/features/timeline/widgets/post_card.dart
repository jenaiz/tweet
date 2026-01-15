import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/models/post_model.dart';
import '../../../widgets/rich_text_post.dart';
import '../../../core/services/moderation_service.dart';
import '../../../core/services/api_service.dart';
import '../../../core/models/report_model.dart';
import '../../posts/providers/like_provider.dart';
import '../../posts/providers/repost_provider.dart';
import '../../posts/presentation/widgets/reply_bottom_sheet.dart';
import '../../posts/presentation/pages/post_detail_page.dart';
import '../providers/timeline_provider.dart';
import '../providers/discover_timeline_provider.dart';
import '../../auth/providers/auth_provider.dart';

class PostCard extends ConsumerWidget {
  final PostModel post;

  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final likeNotifier = ref.read(likeProvider.notifier);
    final repostNotifier = ref.read(repostProvider.notifier);

    // Check if this is a repost
    final isRepost = post.repostedPost != null;
    // When clicking on a repost, navigate to the original post
    final postToShow = isRepost && post.repostedPost != null
        ? post.repostedPost!
        : post;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => PostDetailPage(post: postToShow),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Theme.of(context).dividerColor, width: 1),
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Repost indicator
            if (isRepost) ...[
              Row(
                children: [
                  const SizedBox(width: 36),
                  Icon(
                    Icons.repeat,
                    size: 16,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${post.authorDisplayName} reposted',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodySmall?.color,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar - Clickable (show original author if repost)
                GestureDetector(
                  onTap: () => context.push(
                    '/profile/${isRepost ? post.repostedPost!.authorUsername : post.authorUsername}',
                  ),
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    backgroundImage: (() {
                      final avatarUrl = (isRepost && post.repostedPost != null)
                          ? post.repostedPost!.authorAvatarUrl
                          : post.authorAvatarUrl;
                      return avatarUrl != null ? NetworkImage(avatarUrl) : null;
                    })(),
                    child: (() {
                      final avatarUrl = (isRepost && post.repostedPost != null)
                          ? post.repostedPost!.authorAvatarUrl
                          : post.authorAvatarUrl;
                      if (avatarUrl == null) {
                        final displayName =
                            (isRepost && post.repostedPost != null)
                            ? post.repostedPost!.authorDisplayName
                            : post.authorDisplayName;
                        return Text(
                          displayName.isNotEmpty
                              ? displayName[0].toUpperCase()
                              : '?',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                ? Colors.grey[800]
                                : Colors.white,
                          ),
                        );
                      }
                      return null;
                    })(),
                  ),
                ),
                const SizedBox(width: 12),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header (show original author if repost)
                      _buildHeader(context, ref, isRepost),
                      const SizedBox(height: 4),

                      // Content (show original content if repost)
                      RichTextPost(
                        text: (isRepost && post.repostedPost != null)
                            ? post.repostedPost!.content
                            : post.content,
                        defaultStyle: TextStyle(
                          fontSize: 15,
                          height: 1.4,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                        onHashtagTap: (tag) {
                          // Navigate to hashtag page
                          context.push('/hashtag/$tag');
                        },
                        onMentionTap: (username) {
                          // Navigate to user profile
                          context.push('/profile/$username');
                        },
                      ),

                      // Media (show original media if repost)
                      _buildMedia(isRepost),

                      const SizedBox(height: 12),

                      // Actions (always show the repost's stats)
                      _buildActions(context, ref, likeNotifier, repostNotifier),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, bool isRepost) {
    final displayPost = (isRepost && post.repostedPost != null)
        ? post.repostedPost!
        : post;

    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => context.push('/profile/${displayPost.authorUsername}'),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    displayPost.authorDisplayName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (displayPost.authorIsVerified) ...[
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
                    '@${displayPost.authorUsername}',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodySmall?.color,
                      fontSize: 15,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '· ${timeago.format(displayPost.createdAt)}',
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodySmall?.color,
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
          color: Theme.of(context).iconTheme.color,
          onPressed: () {
            final currentUser = ref.read(authProvider).user;
            final isOwnPost = currentUser?.id == displayPost.userId;

            if (!isOwnPost) {
              _showPostMenuBottomSheet(context, displayPost);
            }
          },
        ),
      ],
    );
  }

  Widget _buildMedia(bool isRepost) {
    final displayPost = (isRepost && post.repostedPost != null)
        ? post.repostedPost!
        : post;

    if (displayPost.mediaUrls != null && displayPost.mediaUrls!.isNotEmpty) {
      // Ensure URL is absolute
      String imageUrl = displayPost.mediaUrls!.first;
      if (!imageUrl.startsWith('http')) {
        imageUrl = 'http://localhost:8000$imageUrl';
      }

      return Column(
        children: [
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              imageUrl,
              width: double.infinity,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  height: 200,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                          : null,
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                print('Error loading image: $imageUrl');
                print('Error: $error');
                return Container(
                  height: 200,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.broken_image,
                          size: 48,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Failed to load image',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildActions(
    BuildContext context,
    WidgetRef ref,
    dynamic likeNotifier,
    dynamic repostNotifier,
  ) {
    final iconColor = Theme.of(context).iconTheme.color ?? Colors.grey;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _ActionButton(
          icon: Icons.chat_bubble_outline,
          count: post.repliesCount,
          color: iconColor,
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => ReplyBottomSheet(parentPost: post),
            );
          },
          stopPropagation: true,
        ),
        _ActionButton(
          icon: Icons.repeat,
          count: post.repostsCount,
          color: iconColor,
          onTap: () async {
            final success = await repostNotifier.createRepost(post.id);
            if (success != null) {
              final updatedPost = post.copyWith(
                repostsCount: post.repostsCount + 1,
              );
              ref.read(timelineProvider.notifier).updatePost(updatedPost);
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
                      ref.read(repostProvider).error ?? 'Failed to repost',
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
          icon: post.isLikedByUser ? Icons.favorite : Icons.favorite_border,
          count: post.likesCount,
          color: post.isLikedByUser ? Colors.pink : iconColor,
          onTap: () => likeNotifier.toggleLike(post.id, post.isLikedByUser),
        ),
        _ActionButton(
          icon: Icons.bar_chart,
          count: post.viewsCount,
          color: iconColor,
          showCount: false,
          onTap: () {},
        ),
        _ActionButton(
          icon: Icons.share_outlined,
          count: 0,
          color: iconColor,
          showCount: false,
          onTap: () {},
        ),
      ],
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
    if (stopPropagation) {
      // For actions that should not trigger parent onTap (like reply, repost)
      return GestureDetector(
        onTap: () {
          // Stop event bubbling to parent
        },
        child: InkWell(
          onTap: onTap,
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

    // For actions that can propagate (like views, share)
    return InkWell(
      onTap: onTap,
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

// ==================== Global Moderation Functions ====================

void _showPostMenuBottomSheet(BuildContext context, PostModel post) {
  showModalBottomSheet(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.flag),
            title: const Text('Report Post'),
            onTap: () {
              Navigator.of(context).pop();
              _showReportPostDialog(context, post);
            },
          ),
        ],
      ),
    ),
  );
}

void _showReportPostDialog(BuildContext context, PostModel post) {
  ReportReason? selectedReason;
  final additionalInfoController = TextEditingController();

  showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('Report Post'),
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
                    await _reportPost(
                      context,
                      post.id,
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

Future<void> _reportPost(
  BuildContext context,
  String postId,
  ReportReason reason,
  String additionalInfo,
) async {
  try {
    final moderationService = ModerationService(ApiService());
    final request = ReportCreateRequest(
      reportedEntityType: ReportEntityType.post,
      reportedEntityId: postId,
      reason: reason,
      additionalInfo: additionalInfo.isNotEmpty ? additionalInfo : null,
    );

    await moderationService.createReport(request);

    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Post reported')));
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error reporting post: $e')));
    }
  }
}
