import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/providers.dart';
import '../../core/domain/entities/settings.dart';
import '../../core/sharing/writer/bharosa_file_writer.dart';
import '../../platform/share_sheet/share_sheet.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsRepo = ref.watch(settingsRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // ── Data ──────────────────────────────────────────────────────────
          const _SectionHeader('Data'),
          const _BackupWarningCard(),
          ListTile(
            leading: const Icon(Icons.upload_outlined),
            title: const Text('Export My Bharosa'),
            subtitle: const Text('Save a backup of all your providers'),
            onTap: () => _exportBackup(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('Restore from backup'),
            subtitle: const Text('Import a .bh backup file'),
            onTap: () => _restoreFromFile(context, ref),
          ),
          ListTile(
            leading: Icon(Icons.delete_forever_outlined,
                color: Theme.of(context).colorScheme.error),
            title: Text('Delete all data',
                style: TextStyle(
                    color: Theme.of(context).colorScheme.error)),
            subtitle: const Text('Permanently remove all providers'),
            onTap: () => _confirmDeleteAll(context, ref),
          ),
          const Divider(),
          // ── Import shared .bh ─────────────────────────────────────────────
          const _SectionHeader('Sharing'),
          ListTile(
            leading: const Icon(Icons.file_open),
            title: const Text('Import shared .bh file'),
            subtitle: const Text('Open a provider or list shared by a contact'),
            onTap: () => _importFromFile(context, ref),
          ),
          const Divider(),
          // ── Privacy ───────────────────────────────────────────────────────
          const _SectionHeader('Privacy — Sharing Defaults'),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              'These defaults apply when you share a provider. '
              'You can adjust them per-share before sending.',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ),
          StreamBuilder<ShareSettings>(
            stream: settingsRepo.watchShareSettings(),
            builder: (context, snap) {
              final s = snap.data ?? const ShareSettings();
              return Column(
                children: [
                  _ShareToggle(
                    label: 'Include phone number',
                    value: s.includePhone,
                    onChanged: (v) => settingsRepo
                        .saveShareSettings(s.copyWith(includePhone: v)),
                  ),
                  _ShareToggle(
                    label: 'Include notes',
                    value: s.includeNotes,
                    onChanged: (v) => settingsRepo
                        .saveShareSettings(s.copyWith(includeNotes: v)),
                  ),
                  _ShareToggle(
                    label: 'Include pricing note',
                    value: s.includePrice,
                    onChanged: (v) => settingsRepo
                        .saveShareSettings(s.copyWith(includePrice: v)),
                  ),
                  _ShareToggle(
                    label: 'Include location',
                    value: s.includeLocation,
                    onChanged: (v) => settingsRepo
                        .saveShareSettings(s.copyWith(includeLocation: v)),
                  ),
                  _ShareToggle(
                    label: 'Include recommender info',
                    value: s.includeRecommender,
                    onChanged: (v) => settingsRepo
                        .saveShareSettings(s.copyWith(includeRecommender: v)),
                  ),
                ],
              );
            },
          ),
          const Divider(),
          // ── Appearance ────────────────────────────────────────────────────
          const _SectionHeader('Appearance'),
          StreamBuilder<AppPreferences>(
            stream: settingsRepo.watchAppPreferences(),
            builder: (context, snap) {
              final prefs = snap.data ?? const AppPreferences();
              return Column(
                children: AppTheme.values.map((theme) {
                  return RadioListTile<AppTheme>(
                    title: Text(_themeLabel(theme)),
                    value: theme,
                    groupValue: prefs.theme,
                    onChanged: (v) => settingsRepo.saveAppPreferences(
                      prefs.copyWith(theme: v),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const Divider(),
          // ── About ─────────────────────────────────────────────────────────
          const _SectionHeader('About'),
          ListTile(
            title: const Text('Bharosa Hai'),
            subtitle: const Text('v1.0.0'),
            leading: const Icon(Icons.info_outline),
          ),
        ],
      ),
    );
  }

  String _themeLabel(AppTheme t) => switch (t) {
        AppTheme.system => 'System default',
        AppTheme.light => 'Light',
        AppTheme.dark => 'Dark',
      };

  Future<void> _exportBackup(BuildContext context, WidgetRef ref) async {
    try {
      final builder = ref.read(backupPayloadBuilderProvider);
      final envelope = await builder.build();

      final providerCount =
          (envelope.payload['exportedProviderCount'] as int?) ?? 0;

      if (providerCount == 0) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nothing to export yet.')),
        );
        return;
      }

      final now = DateTime.now();
      final dateStr =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
      final filename = 'bharosa_backup_$dateStr.bh';

      final file = await const BharosaFileWriter().write(envelope, filename);
      if (!context.mounted) return;
      await ShareSheet.shareFile(file);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Couldn't export your data. Please try again."),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _restoreFromFile(BuildContext context, WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return;
    final path = result.files.first.path;
    if (path == null) return;
    try {
      final bytes = await File(path).readAsBytes();
      if (!context.mounted) return;
      ref.read(incomingBackupProvider.notifier).state = bytes;
      context.push('/restore');
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to read file: $e')),
      );
    }
  }

  Future<void> _importFromFile(BuildContext context, WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return;
    final path = result.files.first.path;
    if (path == null) return;
    try {
      final bytes = await File(path).readAsBytes();
      if (!context.mounted) return;
      ref.read(incomingFileProvider.notifier).state = bytes;
      context.push('/receive');
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to read file: $e')),
      );
    }
  }

  Future<void> _confirmDeleteAll(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete all data?'),
        content: const Text(
            'This will permanently delete all your providers and custom categories. '
            'This cannot be undone. Export a backup first if you want to keep your data.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete everything'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final db = ref.read(appDatabaseProvider);
      await db.deleteAllUserData();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All data deleted.')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Delete failed. Your data was not changed.'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }
}

class _BackupWarningCard extends StatelessWidget {
  const _BackupWarningCard();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Card(
        color: colors.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline,
                  size: 20, color: colors.onSecondaryContainer),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Your Bharosa Hai data is stored only on this device. '
                  'Export a backup regularly to avoid losing it if you change phones.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSecondaryContainer,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}

class _ShareToggle extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ShareToggle(
      {required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(label),
      value: value,
      onChanged: onChanged,
    );
  }
}
