import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../providers/post_service.dart';
import '../../../timeline/providers/timeline_provider.dart';
import '../../../../core/services/image_upload_service.dart';

class CreatePostPage extends ConsumerStatefulWidget {
  const CreatePostPage({super.key});

  @override
  ConsumerState<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends ConsumerState<CreatePostPage> {
  final TextEditingController _contentController = TextEditingController();
  final PostService _postService = PostService();
  final ImageUploadService _imageUploadService = ImageUploadService();
  bool _isPosting = false;
  final List<File> _selectedImages = [];
  final List<Uint8List> _selectedImageBytes = [];
  final List<String> _uploadedImageUrls = [];

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  int get _characterCount => _contentController.text.length;
  int get _remainingCharacters => 280 - _characterCount;
  bool get _canPost =>
      (_characterCount > 0 || _selectedImages.isNotEmpty) &&
      _characterCount <= 280 &&
      !_isPosting;

  Color get _counterColor {
    if (_remainingCharacters < 0) return Colors.red;
    if (_remainingCharacters < 20) return Colors.orange;
    return Colors.grey;
  }

  Future<void> _handlePost() async {
    if (!_canPost) return;

    setState(() => _isPosting = true);

    try {
      // Upload images first if any
      _uploadedImageUrls.clear();
      for (int i = 0; i < _selectedImages.length; i++) {
        print('Uploading image ${i + 1}/${_selectedImages.length}...');
        final url = await _imageUploadService.uploadMedia(
          _selectedImages[i],
          bytes: _selectedImageBytes[i],
        );
        print('Image uploaded successfully: $url');
        _uploadedImageUrls.add(url);
      }

      print('Creating post...');
      print('Content: "${_contentController.text.trim()}"');
      print('Media URLs: $_uploadedImageUrls');

      // Create the post with images
      await _postService.createPost(
        content: _contentController.text.trim(),
        mediaUrls: _uploadedImageUrls.isNotEmpty ? _uploadedImageUrls : null,
      );

      print('Post created successfully!');

      // Refresh timeline
      if (mounted) {
        await ref.read(timelineProvider.notifier).refresh();

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Post published!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );

          // Go back to timeline
          Navigator.of(context).pop();
        }
      }
    } catch (e, stackTrace) {
      print('Error creating post: $e');
      print('Stack trace: $stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPosting = false);
      }
    }
  }

  Future<void> _handleImageSelected(File? image) async {
    if (image != null && _selectedImages.length < 4) {
      final bytes = await image.readAsBytes();
      setState(() {
        _selectedImages.add(image);
        _selectedImageBytes.add(bytes);
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
      _selectedImageBytes.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.close,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: _canPost ? _handlePost : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1DA1F2),
                disabledBackgroundColor: const Color(
                  0xFF1DA1F2,
                ).withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              child: _isPosting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Post',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.grey.shade300,
                    child: Text(
                      user?.profile?.displayName?[0].toUpperCase() ?? 'U',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Content input
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _contentController,
                          autofocus: true,
                          maxLines: null,
                          maxLength: 280,
                          style: const TextStyle(fontSize: 18),
                          decoration: const InputDecoration(
                            hintText: "What's happening?",
                            border: InputBorder.none,
                            counterText: '', // Hide default counter
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        // Image previews
                        if (_selectedImages.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: List.generate(
                              _selectedImages.length,
                              (index) => Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: kIsWeb
                                        ? Image.memory(
                                            _selectedImageBytes[index],
                                            width: 150,
                                            height: 150,
                                            fit: BoxFit.cover,
                                          )
                                        : Image.file(
                                            _selectedImages[index],
                                            width: 150,
                                            height: 150,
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
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom toolbar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                // Media buttons
                IconButton(
                  icon: Icon(Icons.image_outlined, color: Colors.blue.shade400),
                  onPressed: _selectedImages.length < 4
                      ? () async {
                          // Pick image directly from gallery
                          final picker = ImagePicker();
                          final XFile? image = await picker.pickImage(
                            source: ImageSource.gallery,
                            maxWidth: 1920,
                            maxHeight: 1920,
                            imageQuality: 85,
                          );
                          if (image != null) {
                            _handleImageSelected(File(image.path));
                          }
                        }
                      : null,
                ),
                IconButton(
                  icon: Icon(
                    Icons.gif_box_outlined,
                    color: Colors.blue.shade400,
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('GIF picker coming soon!')),
                    );
                  },
                ),
                IconButton(
                  icon: Icon(Icons.poll_outlined, color: Colors.blue.shade400),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Polls coming soon!')),
                    );
                  },
                ),
                IconButton(
                  icon: Icon(
                    Icons.emoji_emotions_outlined,
                    color: Colors.blue.shade400,
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Emoji picker coming soon!'),
                      ),
                    );
                  },
                ),

                const Spacer(),

                // Character counter
                if (_characterCount > 0) ...[
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: CircularProgressIndicator(
                          value: _characterCount / 280,
                          strokeWidth: 2,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _counterColor,
                          ),
                        ),
                      ),
                      if (_remainingCharacters <= 20)
                        Text(
                          _remainingCharacters.toString(),
                          style: TextStyle(
                            fontSize: 12,
                            color: _counterColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 8),
                ],

                // Divider
                if (_characterCount > 0) ...[
                  Container(width: 1, height: 24, color: Colors.grey.shade300),
                  const SizedBox(width: 8),
                ],

                // Add button (for threads - placeholder)
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.blue.shade400),
                  ),
                  child: Icon(Icons.add, size: 18, color: Colors.blue.shade400),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
