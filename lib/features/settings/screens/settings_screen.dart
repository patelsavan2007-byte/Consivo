import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          _SectionHeader(title: 'Appearance'),
          ListTile(
            title: const Text('Theme Mode'),
            subtitle: Text(_themeLabel(settings.themePreference)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showThemePicker(context, ref),
          ),
          const Divider(),
          _SectionHeader(title: 'Notifications'),
          SwitchListTile(
            title: const Text('Enable Reminders'),
            value: settings.notificationsEnabled,
            onChanged: (v) => notifier.setNotifications(v),
          ),
          ListTile(
            title: const Text('Default Reminder Time'),
            subtitle: Text(settings.defaultReminderTime),
            enabled: settings.notificationsEnabled,
            onTap: () async {
              final parts = settings.defaultReminderTime.split(':');
              final picked = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(
                  hour: int.tryParse(parts[0]) ?? 7,
                  minute: int.tryParse(parts[1]) ?? 0,
                ),
              );
              if (picked != null) {
                final t = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                notifier.setDefaultReminder(t);
              }
            },
          ),
          const Divider(),
          _SectionHeader(title: 'About'),
          const ListTile(
            title: Text('App Version'),
            trailing: Text('1.0.0'),
          ),
          ListTile(
            title: const Text('About Consivo'),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Consivo',
                applicationVersion: '1.0.0',
                applicationIcon: const Icon(Icons.check_circle, color: AppColors.primary, size: 48),
                children: [
                  const Text('Consivo is a modern habit tracker designed to help you build better routines and track your progress effectively.'),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  String _themeLabel(ThemePreference p) {
    return switch (p) {
      ThemePreference.light => 'Light',
      ThemePreference.dark => 'Dark',
      ThemePreference.system => 'System Default',
    };
  }

  void _showThemePicker(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: ThemePreference.values.map((p) {
            return ListTile(
              title: Text(_themeLabel(p)),
              onTap: () {
                ref.read(settingsProvider.notifier).setThemePreference(p);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: AppTextStyles.caption(context).copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
