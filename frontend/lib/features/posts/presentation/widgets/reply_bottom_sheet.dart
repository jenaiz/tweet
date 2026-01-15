import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../core/models/post_model.dart';
import '../../../../core/services/image_upload_service.dart';
import '../../../timeline/providers/timeline_provider.dart';
import '../../../timeline/providers/discover_timeline_provider.dart';
import '../../providers/reply_provider.dart';

class ReplyBottomSheet extends ConsumerStatefulWidget {
  final PostModel parentPost;

  const ReplyBottomSheet({super.key, required this.parentPost});

  @override
  ConsumerState<ReplyBottomSheet> createState() => _ReplyBottomSheetState();
}

class _ReplyBottomSheetState extends ConsumerState<ReplyBottomSheet> {
  final TextEditingController _contentController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ImageUploadService _imageUploadService = ImageUploadService();
  final ImagePicker _picker = ImagePicker();

  final List<File> _selectedImages = [];
  final List<Uint8List> _selectedImageBytes = [];
  final List<String> _uploadedImageUrls = [];
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Auto-focus on the text field when the sheet opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _contentController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (_selectedImages.length >= 4) return;

    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null) {
        final file = File(image.path);
        final bytes = await image.readAsBytes();

        setState(() {
          _selectedImages.add(file);
          _selectedImageBytes.add(bytes);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
      _selectedImageBytes.removeAt(index);
    });
  }

  Future<void> _handleReply() async {
    if (_isSubmitting) return;

    final content = _contentController.text.trim();
    if (content.isEmpty && _selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add some text or an image'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // Upload images if any
      _uploadedImageUrls.clear();
      for (int i = 0; i < _selectedImages.length; i++) {
        final url = await _imageUploadService.uploadMedia(
          _selectedImages[i],
          bytes: _selectedImageBytes[i],
        );
        _uploadedImageUrls.add(url);
      }

      // Create reply
      final reply = await ref
          .read(replyProvider.notifier)
          .createReply(
            postId: widget.parentPost.id,
            content: content,
            mediaUrls: _uploadedImageUrls.isNotEmpty
                ? _uploadedImageUrls
                : null,
          );

      // Update the parent post's reply count in timelines
      final updatedPost = widget.parentPost.copyWith(
        repliesCount: widget.parentPost.repliesCount + 1,
      );
      ref.read(timelineProvider.notifier).updatePost(updatedPost);
      ref.read(discoverTimelineProvider.notifier).updatePost(updatedPost);

      if (mounted) {
        Navigator.pop(context, reply);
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
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final charCount = _contentController.text.length;
    final isOverLimit = charCount > 280;
    final canSubmit =
        !_isSubmitting &&
        !isOverLimit &&
        (_contentController.text.trim().isNotEmpty ||
            _selectedImages.isNotEmpty);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).dividerColor,
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
                const Spacer(),
                Text(
                  'Reply',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                TextButton(
                  onPressed: canSubmit ? _handleReply : null,
                  style: TextButton.styleFrom(
                    backgroundColor: canSubmit
                        ? const Color(0xFF1DA1F2)
                        : (Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey.shade800
                              : Colors.grey.shade300),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey.shade800
                        : Colors.grey.shade300,
                    disabledForegroundColor:
                        Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey.shade600
                        : Colors.grey.shade500,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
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
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Parent post with reply line
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Avatar and connecting line
                        Column(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: Colors.grey.shade300,
                              backgroundImage:
                                  widget.parentPost.authorAvatarUrl != null
                                  ? NetworkImage(
                                      widget.parentPost.authorAvatarUrl!,
                                    )
                                  : null,
                              child: widget.parentPost.authorAvatarUrl == null
                                  ? Text(
                                      widget.parentPost.authorDisplayName[0]
                                          .toUpperCase(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 4),
                            Expanded(
                              child: Container(
                                width: 2,
                                color: Colors.grey.shade400,
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                        const SizedBox(width: 12),
                        // Post content
                        Expanded(child: _buildParentPostContent()),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Replying to
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      'Replying to @${widget.parentPost.authorUsername}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Reply text field
                  TextField(
                    controller: _contentController,
                    focusNode: _focusNode,
                    maxLines: null,
                    minLines: 3,
                    maxLength: 280,
                    decoration: const InputDecoration(
                      hintText: 'Post your reply',
                      border: InputBorder.none,
                      counterText: '',
                    ),
                    style: const TextStyle(fontSize: 16),
                    onChanged: (_) => setState(() {}),
                  ),

                  // Image previews
                  if (_selectedImages.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildImagePreviews(),
                  ],
                ],
              ),
            ),
          ),

          // Bottom toolbar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Theme.of(context).dividerColor,
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                // Image picker button
                IconButton(
                  icon: Icon(
                    Icons.image_outlined,
                    color: _selectedImages.length < 4
                        ? const Color(0xFF1DA1F2)
                        : Colors.grey,
                  ),
                  onPressed: _selectedImages.length < 4 ? _pickImage : null,
                  tooltip: 'Add image',
                ),

                const Spacer(),

                // Character count
                Text(
                  '$charCount/280',
                  style: TextStyle(
                    color: isOverLimit ? Colors.red : Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParentPostContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Author info
        Row(
          children: [
            Text(
              widget.parentPost.authorDisplayName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                '@${widget.parentPost.authorUsername}',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '· ${timeago.format(widget.parentPost.createdAt)}',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
            ),
          ],
        ),

        const SizedBox(height: 4),

        // Post content
        Text(widget.parentPost.content, style: const TextStyle(fontSize: 15)),

        // Media if present
        if (widget.parentPost.mediaUrls != null &&
            widget.parentPost.mediaUrls!.isNotEmpty) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              widget.parentPost.mediaUrls!.first,
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 200,
                  color: Colors.grey.shade300,
                  child: const Center(
                    child: Icon(Icons.broken_image, size: 40),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildImagePreviews() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(_selectedImages.length, (index) {
        return Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: kIsWeb
                  ? Image.memory(
                      _selectedImageBytes[index],
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    )
                  : Image.memory(
                      _selectedImageBytes[index],
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: () => _removeImage(index),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 16),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
