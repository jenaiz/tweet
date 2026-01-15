import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/providers/theme_provider.dart';
import '../widgets/settings_tile.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // Account Section (Coming Soon)
          SettingsSection(
            title: 'ACCOUNT',
            children: [
              SettingsTile(
                icon: Icons.person_outline,
                title: 'Change Username',
                subtitle: 'Coming soon',
                onTap: null, // Disabled for now
                trailing: const Chip(
                  label: Text('Soon', style: TextStyle(fontSize: 11)),
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                  visualDensity: VisualDensity.compact,
                ),
              ),
              SettingsTile(
                icon: Icons.email_outlined,
                title: 'Change Email',
                subtitle: 'Coming soon',
                onTap: null, // Disabled for now
                trailing: const Chip(
                  label: Text('Soon', style: TextStyle(fontSize: 11)),
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                  visualDensity: VisualDensity.compact,
                ),
              ),
              SettingsTile(
                icon: Icons.link,
                title: 'Linked Accounts',
                subtitle: 'Manage Google and Apple accounts',
                onTap: () => context.push('/settings/linked-accounts'),
              ),
            ],
          ),

          // Privacy & Safety Section
          SettingsSection(
            title: 'PRIVACY & SAFETY',
            children: [
              SettingsTile(
                icon: Icons.security_outlined,
                title: 'Moderation',
                subtitle: 'Blocked and muted users',
                onTap: () => context.push('/settings/moderation'),
              ),
            ],
          ),

          // Appearance Section
          SettingsSection(
            title: 'APPEARANCE',
            children: [
              SettingsTile(
                icon: Icons.dark_mode_outlined,
                title: 'Dark Mode',
                subtitle: _getThemeDescription(themeState.themeMode),
                trailing: Switch(
                  value: themeState.themeMode == ThemeMode.dark,
                  onChanged: (value) {
                    ref
                        .read(themeProvider.notifier)
                        .setTheme(value ? ThemeMode.dark : ThemeMode.light);
                  },
                ),
              ),
            ],
          ),

          // About Section
          SettingsSection(
            title: 'ABOUT',
            children: [
              SettingsTile(
                icon: Icons.info_outline,
                title: 'About',
                subtitle: 'Version and information',
                onTap: () => context.push('/settings/about'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getThemeDescription(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light mode enabled';
      case ThemeMode.dark:
        return 'Dark mode enabled';
      case ThemeMode.system:
        return 'Follow system settings';
    }
  }
}
