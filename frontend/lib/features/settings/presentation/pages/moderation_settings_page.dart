import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/settings_tile.dart';

class ModerationSettingsPage extends StatelessWidget {
  const ModerationSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Moderation')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Manage blocked and muted users',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ),
          SettingsTile(
            icon: Icons.block_outlined,
            title: 'Blocked Users',
            subtitle: 'Users you have blocked',
            iconColor: Colors.red,
            onTap: () => context.push('/blocked-users'),
          ),
          SettingsTile(
            icon: Icons.volume_off_outlined,
            title: 'Muted Users',
            subtitle: 'Users you have muted',
            iconColor: Colors.orange,
            onTap: () => context.push('/muted-users'),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'What\'s the difference?',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildInfoCard(
                  context,
                  icon: Icons.block,
                  color: Colors.red,
                  title: 'Blocked',
                  description:
                      'Blocked users cannot see your posts or interact with you. They won\'t be notified.',
                ),
                const SizedBox(height: 12),
                _buildInfoCard(
                  context,
                  icon: Icons.volume_off,
                  color: Colors.orange,
                  title: 'Muted',
                  description:
                      'You won\'t see posts from muted users in your feed, but they can still interact with you.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontWeight: FontWeight.bold, color: color),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
