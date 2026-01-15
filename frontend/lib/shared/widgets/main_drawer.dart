import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../core/models/user_model.dart';

class MainDrawer extends ConsumerWidget {
  const MainDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Drawer(
      child: Column(
        children: [
          // Header with user info
          _buildUserHeader(context, user),

          // Navigation items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildNavigationItem(
                  context,
                  icon: Icons.home_outlined,
                  title: 'Home',
                  onTap: () {
                    context.pop(); // Close drawer
                    context.go('/');
                  },
                ),
                _buildNavigationItem(
                  context,
                  icon: Icons.person_outline,
                  title: 'Profile',
                  onTap: () {
                    context.pop();
                    if (user != null) {
                      context.go('/profile/${user.id}');
                    }
                  },
                ),
                _buildNavigationItem(
                  context,
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  onTap: () {
                    context.pop();
                    context.go('/notifications');
                  },
                ),
                _buildNavigationItem(
                  context,
                  icon: Icons.search_outlined,
                  title: 'Search',
                  onTap: () {
                    context.pop();
                    context.go('/search');
                  },
                ),
                const Divider(),

                // Settings & About
                _buildNavigationItem(
                  context,
                  icon: Icons.settings_outlined,
                  title: 'Settings',
                  onTap: () {
                    context.pop();
                    context.push('/settings');
                  },
                ),
                _buildNavigationItem(
                  context,
                  icon: Icons.info_outline,
                  title: 'About',
                  onTap: () {
                    context.pop();
                    context.push('/settings/about');
                  },
                ),
              ],
            ),
          ),

          // Logout button at bottom
          const Divider(),
          _buildNavigationItem(
            context,
            icon: Icons.logout_outlined,
            title: 'Logout',
            onTap: () => _handleLogout(context, ref),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildUserHeader(BuildContext context, UserModel? user) {
    return UserAccountsDrawerHeader(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
      ),
      currentAccountPicture: CircleAvatar(
        backgroundImage: user?.profile?.avatarUrl != null
            ? NetworkImage(user!.profile!.avatarUrl!)
            : null,
        child: user?.profile?.avatarUrl == null
            ? Text(
                user?.username.substring(0, 1).toUpperCase() ?? 'U',
                style: const TextStyle(fontSize: 24),
              )
            : null,
      ),
      accountName: Text(
        user?.profile?.displayName ?? user?.username ?? 'User',
        style: TextStyle(
          color: Theme.of(context).colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.bold,
        ),
      ),
      accountEmail: Row(
        children: [
          Text(
            '@${user?.username ?? 'username'}',
            style: TextStyle(
              color: Theme.of(
                context,
              ).colorScheme.onPrimaryContainer.withOpacity(0.8),
            ),
          ),
          const SizedBox(width: 16),
          // Stats - followers/following
          _buildStatsRow(context, user),
        ],
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, UserModel? user) {
    if (user?.profile == null) return const SizedBox.shrink();

    final followersCount = user?.profile?.followersCount ?? 0;
    final followingCount = user?.profile?.followingCount ?? 0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildStatChip(
          context,
          '$followingCount Following',
          Icons.person_add_outlined,
        ),
        const SizedBox(width: 8),
        _buildStatChip(
          context,
          '$followersCount Followers',
          Icons.people_outline,
        ),
      ],
    );
  }

  Widget _buildStatChip(BuildContext context, String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(leading: Icon(icon), title: Text(title), onTap: onTap);
  }

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await ref.read(authProvider.notifier).logout();
      if (context.mounted) {
        context.go('/login');
      }
    }
  }
}
