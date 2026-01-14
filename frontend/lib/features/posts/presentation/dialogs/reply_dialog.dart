import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../core/models/post_model.dart';
import '../../../timeline/providers/timeline_provider.dart';
import '../../../timeline/providers/discover_timeline_provider.dart';
import '../../providers/reply_provider.dart';

class ReplyDialog extends ConsumerStatefulWidget {
  final PostModel parentPost;

  const ReplyDialog({super.key, required this.parentPost});

  @override
  ConsumerState<ReplyDialog> createState() => _ReplyDialogState();
}

class _ReplyDialogState extends ConsumerState<ReplyDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submitReply() async {
    final content = _controller.text.trim();
    if (content.isEmpty || _isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      final reply = await ref
          .read(replyProvider.notifier)
          .createReply(postId: widget.parentPost.id, content: content);

      // Update the parent post's reply count in timelines
      ref
          .read(timelineProvider.notifier)
          .updatePost(
            widget.parentPost.copyWith(
              repliesCount: widget.parentPost.repliesCount + 1,
            ),
          );
      ref
          .read(discoverTimelineProvider.notifier)
          .updatePost(
            widget.parentPost.copyWith(
              repliesCount: widget.parentPost.repliesCount + 1,
            ),
          );

      if (mounted) {
        context.pop(reply); // Return the created reply
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reply posted!'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to post reply: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final charCount = _controller.text.length;
    final isOverLimit = charCount > 280;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => context.pop(),
                ),
                const Spacer(),
                const Text(
                  'Reply',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                const SizedBox(width: 48), // Balance the close button
              ],
            ),

            const SizedBox(height: 16),

            // Parent post preview
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.grey[100]
                    : Colors.grey[900],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(context).dividerColor.withOpacity(0.5),
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Theme.of(context).brightness == Brightness.light
                        ? Colors.grey[300]
                        : Colors.grey[700],
                    backgroundImage: widget.parentPost.authorAvatarUrl != null
                        ? NetworkImage(widget.parentPost.authorAvatarUrl!)
                        : null,
                    child: widget.parentPost.authorAvatarUrl == null
                        ? Text(
                            widget.parentPost.authorDisplayName[0]
                                .toUpperCase(),
                            style: TextStyle(
                              color: Theme.of(context).brightness == Brightness.light
                                  ? Colors.grey[800]
                                  : Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              widget.parentPost.authorDisplayName,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).textTheme.bodyLarge?.color,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '@${widget.parentPost.authorUsername}',
                              style: TextStyle(
                                color: Theme.of(context).textTheme.bodySmall?.color,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '· ${timeago.format(widget.parentPost.createdAt)}',
                              style: TextStyle(
                                color: Theme.of(context).textTheme.bodySmall?.color,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.parentPost.content,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            color: Theme.of(context).textTheme.bodyMedium?.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Reply text area
            TextField(
              controller: _controller,
              autofocus: true,
              maxLines: 5,
              maxLength: 280,
              decoration: InputDecoration(
                hintText: 'Post your reply',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                counterText: '',
              ),
              onChanged: (_) => setState(() {}),
            ),

            const SizedBox(height: 8),

            // Character count and submit button
            Row(
              children: [
                Text(
                  '$charCount/280',
                  style: TextStyle(
                    color: isOverLimit ? Colors.red : Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed:
                      _controller.text.trim().isEmpty ||
                          isOverLimit ||
                          _isSubmitting
                      ? null
                      : _submitReply,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1DA1F2),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text('Reply'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
