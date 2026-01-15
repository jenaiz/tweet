import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../services/user_service.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();
  final _bioController = TextEditingController();
  final _locationController = TextEditingController();
  final _websiteController = TextEditingController();
  final UserService _userService = UserService();

  File? _avatarFile;
  File? _bannerFile;
  Uint8List? _avatarBytes;
  Uint8List? _bannerBytes;
  String? _avatarUrl;
  String? _bannerUrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    // Refresh user data from backend first
    await ref.read(authProvider.notifier).refreshUser();

    // Now read the fresh data
    final user = ref.read(authProvider).user;
    final profile = user?.profile;

    print('═══════════════════════════════════════════════');
    print('EditProfilePage - After refresh');
    print('User exists: ${user != null}');
    print('Profile exists: ${profile != null}');
    if (user != null) {
      print('User ID: ${user.id}');
      print('User email: ${user.email}');
      print('User username: ${user.username}');
    }
    if (profile != null) {
      print('Profile displayName: ${profile.displayName}');
      print('Profile bio: ${profile.bio}');
      print('Profile location: ${profile.location}');
      print('Profile website: ${profile.website}');
      print('Profile avatarUrl: ${profile.avatarUrl}');
      print('Profile bannerUrl: ${profile.bannerUrl}');
    }
    print('═══════════════════════════════════════════════');

    if (user != null && profile != null) {
      setState(() {
        _displayNameController.text = profile.displayName ?? '';
        _bioController.text = profile.bio ?? '';
        _locationController.text = profile.location ?? '';
        _websiteController.text = profile.website ?? '';
        _avatarUrl = profile.avatarUrl;
        _bannerUrl = profile.bannerUrl;

        print('Controllers set:');
        print('  displayName: ${_displayNameController.text}');
        print('  bio: ${_bioController.text}');
        print('  location: ${_locationController.text}');
        print('  website: ${_websiteController.text}');
        print('  avatarUrl: $_avatarUrl');
        print('  bannerUrl: $_bannerUrl');
      });
    } else {
      print('⚠️ User or Profile is null, cannot load data');
    }
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _bioController.dispose();
    _locationController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 400,
      maxHeight: 400,
      imageQuality: 85,
    );

    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _avatarFile = File(image.path);
        _avatarBytes = bytes;
      });
    }
  }

  Future<void> _pickBanner() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1500,
      maxHeight: 500,
      imageQuality: 85,
    );

    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _bannerFile = File(image.path);
        _bannerBytes = bytes;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      // Upload avatar if changed
      if (_avatarFile != null) {
        final url = await _userService.uploadAvatar(
          _avatarFile!,
          bytes: _avatarBytes,
        );
        _avatarUrl = url;
      }

      // Upload banner if changed
      if (_bannerFile != null) {
        final url = await _userService.uploadBanner(
          _bannerFile!,
          bytes: _bannerBytes,
        );
        _bannerUrl = url;
      }

      // Update profile text fields
      await _userService.updateProfile(
        displayName: _displayNameController.text.trim().isEmpty
            ? null
            : _displayNameController.text.trim(),
        bio: _bioController.text.trim().isEmpty
            ? null
            : _bioController.text.trim(),
        location: _locationController.text.trim().isEmpty
            ? null
            : _locationController.text.trim(),
        website: _websiteController.text.trim().isEmpty
            ? null
            : _websiteController.text.trim(),
      );

      // Refresh auth user and profile
      await ref.read(authProvider.notifier).refreshUser();

      // Wait a bit to ensure the user is updated
      await Future.delayed(const Duration(milliseconds: 100));

      // Refresh the profile page
      await ref.read(userProfileProvider.notifier).refreshUserProfile();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        Navigator.of(
          context,
        ).pop(true); // Return true to indicate changes were made
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveProfile,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(
                    'Save',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Banner section
              Stack(
                children: [
                  Container(
                    height: 150,
                    width: double.infinity,
                    color: Colors.grey.shade300,
                    child: _bannerFile != null
                        ? (kIsWeb
                              ? Image.memory(_bannerBytes!, fit: BoxFit.cover)
                              : Image.file(_bannerFile!, fit: BoxFit.cover))
                        : _bannerUrl != null
                        ? Image.network(_bannerUrl!, fit: BoxFit.cover)
                        : Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.blue.shade400,
                                  Colors.blue.shade600,
                                ],
                              ),
                            ),
                          ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: CircleAvatar(
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        icon: const Icon(Icons.camera_alt, color: Colors.white),
                        onPressed: _pickBanner,
                      ),
                    ),
                  ),
                ],
              ),

              // Avatar section
              Transform.translate(
                offset: const Offset(0, -40),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Theme.of(
                                  context,
                                ).scaffoldBackgroundColor,
                                width: 4,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 40,
                              backgroundColor: Colors.grey.shade300,
                              backgroundImage: _avatarFile != null
                                  ? (kIsWeb
                                            ? MemoryImage(_avatarBytes!)
                                            : FileImage(_avatarFile!))
                                        as ImageProvider
                                  : _avatarUrl != null
                                  ? NetworkImage(_avatarUrl!)
                                  : null,
                              child: _avatarFile == null && _avatarUrl == null
                                  ? Text(
                                      (currentUser?.profile?.displayName ??
                                              currentUser?.username ??
                                              'U')[0]
                                          .toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: CircleAvatar(
                              radius: 16,
                              backgroundColor: Colors.black54,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                onPressed: _pickAvatar,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Form fields
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _displayNameController,
                      decoration: const InputDecoration(
                        labelText: 'Display Name',
                        border: OutlineInputBorder(),
                      ),
                      maxLength: 50,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _bioController,
                      decoration: const InputDecoration(
                        labelText: 'Bio',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 3,
                      maxLength: 160,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _locationController,
                      decoration: const InputDecoration(
                        labelText: 'Location',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.location_on),
                      ),
                      maxLength: 30,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _websiteController,
                      decoration: const InputDecoration(
                        labelText: 'Website',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.link),
                      ),
                      maxLength: 100,
                      validator: (value) {
                        if (value != null &&
                            value.isNotEmpty &&
                            !Uri.tryParse(value)!.hasScheme) {
                          return 'Please enter a valid URL';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
