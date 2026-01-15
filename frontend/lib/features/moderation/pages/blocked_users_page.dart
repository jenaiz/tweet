import 'package:flutter/material.dart';
import '../../../../core/services/moderation_service.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/models/block_model.dart';

class BlockedUsersPage extends StatefulWidget {
  const BlockedUsersPage({super.key});

  @override
  State<BlockedUsersPage> createState() => _BlockedUsersPageState();
}

class _BlockedUsersPageState extends State<BlockedUsersPage> {
  final ModerationService _moderationService = ModerationService(ApiService());
  List<BlockModel> _blockedUsers = [];
  bool _isLoading = true;
  String? _error;
  int _currentPage = 1;
  int _total = 0;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadBlockedUsers();
  }

  Future<void> _loadBlockedUsers({bool loadMore = false}) async {
    if (loadMore && !_hasMore) return;

    setState(() {
      if (loadMore) {
        _currentPage++;
      } else {
        _isLoading = true;
        _currentPage = 1;
        _blockedUsers = [];
      }
    });

    try {
      final response = await _moderationService.getBlockedUsers(
        page: _currentPage,
        pageSize: 20,
      );

      setState(() {
        if (loadMore) {
          _blockedUsers.addAll(response.blockedUsers);
        } else {
          _blockedUsers = response.blockedUsers;
        }
        _total = response.total;
        _hasMore = _blockedUsers.length < _total;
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

  Future<void> _unblockUser(BlockModel block) async {
    try {
      await _moderationService.unblockUser(block.blockedUserId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unblocked @${block.blockedUsername}')),
        );
        _loadBlockedUsers(); // Refresh list
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error unblocking user: $e')));
      }
    }
  }

  void _showUnblockDialog(BlockModel block) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unblock User'),
        content: Text('Unblock @${block.blockedUsername}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _unblockUser(block);
            },
            child: const Text('Unblock'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Blocked Users'), elevation: 0.5),
      body: _isLoading && _blockedUsers.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _error != null && _blockedUsers.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: $_error'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadBlockedUsers,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : _blockedUsers.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.block, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(
                    'No blocked users',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Users you block will appear here',
                    style: TextStyle(color: Colors.grey.shade500),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadBlockedUsers,
              child: ListView.builder(
                itemCount: _blockedUsers.length + (_hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _blockedUsers.length) {
                    // Load more indicator
                    if (!_isLoading) {
                      _loadBlockedUsers(loadMore: true);
                    }
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  final block = _blockedUsers[index];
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
                            backgroundImage: block.blockedAvatarUrl != null
                                ? NetworkImage(block.blockedAvatarUrl!)
                                : null,
                            child: block.blockedAvatarUrl == null
                                ? Text(
                                    block.blockedUsername[0].toUpperCase(),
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
                                color: Colors.red,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Theme.of(context).cardColor,
                                  width: 2,
                                ),
                              ),
                              padding: const EdgeInsets.all(2),
                              child: const Icon(
                                Icons.block,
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
                            block.blockedDisplayName ?? block.blockedUsername,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: Colors.red.withOpacity(0.3),
                              ),
                            ),
                            child: const Text(
                              '🚫 Blocked',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                          ),
                        ],
                      ),
                      subtitle: Text('@${block.blockedUsername}'),
                      trailing: FilledButton.tonal(
                        onPressed: () => _showUnblockDialog(block),
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text('Unblock'),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
