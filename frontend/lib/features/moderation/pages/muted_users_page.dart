import 'package:flutter/material.dart';
import '../../../../core/services/moderation_service.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/models/mute_model.dart';

class MutedUsersPage extends StatefulWidget {
  const MutedUsersPage({super.key});

  @override
  State<MutedUsersPage> createState() => _MutedUsersPageState();
}

class _MutedUsersPageState extends State<MutedUsersPage> {
  final ModerationService _moderationService = ModerationService(ApiService());
  List<MuteModel> _mutedUsers = [];
  bool _isLoading = true;
  String? _error;
  int _currentPage = 1;
  int _total = 0;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadMutedUsers();
  }

  Future<void> _loadMutedUsers({bool loadMore = false}) async {
    if (loadMore && !_hasMore) return;

    setState(() {
      if (loadMore) {
        _currentPage++;
      } else {
        _isLoading = true;
        _currentPage = 1;
        _mutedUsers = [];
      }
    });

    try {
      final response = await _moderationService.getMutedUsers(
        page: _currentPage,
        pageSize: 20,
      );

      setState(() {
        if (loadMore) {
          _mutedUsers.addAll(response.mutedUsers);
        } else {
          _mutedUsers = response.mutedUsers;
        }
        _total = response.total;
        _hasMore = _mutedUsers.length < _total;
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _unmuteUser(MuteModel mute) async {
    try {
      await _moderationService.unmuteUser(mute.mutedUserId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unmuted @${mute.mutedUsername}')),
        );
        _loadMutedUsers(); // Refresh list
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error unmuting user: $e')));
      }
    }
  }

  void _showUnmuteDialog(MuteModel mute) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unmute User'),
        content: Text('Unmute @${mute.mutedUsername}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _unmuteUser(mute);
            },
            child: const Text('Unmute'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Muted Users'), elevation: 0.5),
      body: _isLoading && _mutedUsers.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _error != null && _mutedUsers.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: $_error'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadMutedUsers,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : _mutedUsers.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.volume_off, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(
                    'No muted users',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Users you mute will appear here',
                    style: TextStyle(color: Colors.grey.shade500),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadMutedUsers,
              child: ListView.builder(
                itemCount: _mutedUsers.length + (_hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _mutedUsers.length) {
                    // Load more indicator
                    if (!_isLoading) {
                      _loadMutedUsers(loadMore: true);
                    }
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  final mute = _mutedUsers[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: ListTile(
                      leading: Stack(
                        children: [
                          CircleAvatar(
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHighest,
                            backgroundImage: mute.mutedAvatarUrl != null
                                ? NetworkImage(mute.mutedAvatarUrl!)
                                : null,
                            child: mute.mutedAvatarUrl == null
                                ? Text(
                                    mute.mutedUsername[0].toUpperCase(),
                                    style: TextStyle(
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
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.orange,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Theme.of(context).cardColor,
                                  width: 2,
                                ),
                              ),
                              padding: const EdgeInsets.all(2),
                              child: const Icon(
                                Icons.volume_off,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      title: Row(
                        children: [
                          Text(
                            mute.mutedDisplayName ?? mute.mutedUsername,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: Colors.orange.withOpacity(0.3),
                              ),
                            ),
                            child: const Text(
                              '🔇 Muted',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                          ),
                        ],
                      ),
                      subtitle: Text('@${mute.mutedUsername}'),
                      trailing: FilledButton.tonal(
                        onPressed: () => _showUnmuteDialog(mute),
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text('Unmute'),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
