import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/providers.dart';
import '../../core/domain/entities/category.dart' as domain;
import '../../core/domain/entities/provider.dart';
import '../../core/sharing/reader/bharosa_file_reader.dart';
import '../../core/sharing/schema/v1/bharosa_backup_payload_v1.dart';
import '../../core/sharing/validator/bharosa_file_validator.dart';

class RestorePreviewScreen extends ConsumerStatefulWidget {
  const RestorePreviewScreen({super.key});

  @override
  ConsumerState<RestorePreviewScreen> createState() =>
      _RestorePreviewScreenState();
}

class _RestorePreviewScreenState extends ConsumerState<RestorePreviewScreen> {
  BharosaBackupPayloadV1? _payload;
  String? _errorMessage;
  bool _loading = true;
  bool _restoring = false;
  bool _skipDuplicates = true;
  Set<String> _duplicateIds = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _parse());
  }

  Future<void> _parse() async {
    final bytes = ref.read(incomingBackupProvider);
    if (bytes == null) {
      setState(() {
        _errorMessage = 'No backup file provided.';
        _loading = false;
      });
      return;
    }

    final reader = BharosaFileReader(const BharosaFileValidator());
    final result = reader.read(bytes);

    if (result is ReadFailure) {
      setState(() {
        _errorMessage = _validationMessage(result.error);
        _loading = false;
      });
      return;
    }

    final envelope = (result as ReadSuccess).envelope;
    if (envelope.type != 'backup') {
      setState(() {
        _errorMessage =
            'This file is not a Bharosa Hai backup. Use "Import shared .bh file" instead.';
        _loading = false;
      });
      return;
    }

    try {
      final payload = BharosaBackupPayloadV1.fromJson(envelope.payload);
      final existing = await ref.read(providerRepositoryProvider).getAll();
      final existingIds = existing.map((p) => p.id).toSet();
      final dupes =
          payload.providers.where((p) => existingIds.contains(p.id)).toSet();

      setState(() {
        _payload = payload;
        _duplicateIds = dupes.map((p) => p.id).toSet();
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _errorMessage = 'Backup file is corrupted or unreadable.';
        _loading = false;
      });
    }
  }

  Future<void> _restore() async {
    final payload = _payload;
    if (payload == null) return;
    setState(() => _restoring = true);

    try {
      final categoryRepo = ref.read(categoryRepositoryProvider);
      final providerRepo = ref.read(providerRepositoryProvider);

      // Restore custom categories only (predefined are already seeded)
      final existingCats = await categoryRepo.getAll();
      final existingCatIds = existingCats.map((c) => c.id).toSet();
      for (final cat in payload.categories) {
        if (!cat.isPredefined && !existingCatIds.contains(cat.id)) {
          await categoryRepo.save(_categoryFromBackup(cat));
        }
      }

      // Restore providers
      int restoredCount = 0;
      for (final p in payload.providers) {
        if (_duplicateIds.contains(p.id) && _skipDuplicates) continue;
        await providerRepo.save(_providerFromBackup(p));
        final rec = p.recommendation;
        if (rec != null) {
          await providerRepo.saveRecommendation(
            Recommendation(
              id: rec.id,
              providerId: p.id,
              recommenderType:
                  RecommenderType.values.byName(rec.recommenderType),
              recommenderName: rec.recommenderName,
              note: rec.note,
              createdAt: rec.createdAt,
            ),
          );
        }
        restoredCount++;
      }

      if (!mounted) return;
      ref.read(incomingBackupProvider.notifier).state = null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('Restored $restoredCount provider${restoredCount == 1 ? '' : 's'}.')),
      );
      context.go('/home');
    } catch (e) {
      if (!mounted) return;
      setState(() => _restoring = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
              'Restore failed. Your existing data was not changed.'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Restore from Backup')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _ErrorBody(message: _errorMessage!)
              : _PreviewBody(
                  payload: _payload!,
                  duplicateIds: _duplicateIds,
                  skipDuplicates: _skipDuplicates,
                  restoring: _restoring,
                  onSkipChanged: (v) => setState(() => _skipDuplicates = v),
                  onRestore: _restore,
                ),
    );
  }

  String _validationMessage(ValidationError error) => switch (error) {
        FileTooLarge() => 'File is too large to be a valid backup.',
        NotBharosaFormat() => 'This is not a Bharosa Hai file.',
        MalformedJson() => 'The backup file is corrupted.',
        UnsupportedVersion(found: final v) =>
          'This backup was created by a newer version of Bharosa Hai (v$v). Please update the app.',
        UnknownType(found: final t) => 'Unknown file type: $t.',
        MissingRequiredField(field: final f) =>
          'Backup file is missing required field: $f.',
      };
}

ServiceProvider _providerFromBackup(BackupProviderV1 p) {
  return ServiceProvider(
    id: p.id,
    name: p.name,
    categoryId: p.categoryId,
    primaryPhone: p.primaryPhone,
    secondaryPhone: p.secondaryPhone,
    whatsapp: p.whatsapp,
    notes: p.notes,
    privateNotes: p.privateNotes,
    priceNote: p.priceNote,
    locationText: p.locationText,
    address: p.address,
    tags: p.tags,
    favorite: p.favorite,
    personalRating: p.personalRating,
    usageCount: p.usageCount,
    lastUsedAt: p.lastUsedAt,
    createdAt: p.createdAt,
    updatedAt: p.updatedAt,
  );
}

domain.Category _categoryFromBackup(BackupCategoryV1 c) {
  return domain.Category(
    id: c.id,
    name: c.name,
    icon: c.icon,
    sortOrder: c.sortOrder,
    isPredefined: false,
    archived: c.archived,
    createdAt: c.createdAt,
    updatedAt: c.updatedAt,
  );
}

// ---------------------------------------------------------------------------

class _ErrorBody extends StatelessWidget {
  final String message;
  const _ErrorBody({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline,
                size: 48, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}

class _PreviewBody extends StatelessWidget {
  final BharosaBackupPayloadV1 payload;
  final Set<String> duplicateIds;
  final bool skipDuplicates;
  final bool restoring;
  final ValueChanged<bool> onSkipChanged;
  final VoidCallback onRestore;

  const _PreviewBody({
    required this.payload,
    required this.duplicateIds,
    required this.skipDuplicates,
    required this.restoring,
    required this.onSkipChanged,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    final newCount =
        payload.providers.where((p) => !duplicateIds.contains(p.id)).length;
    final willRestoreCount =
        skipDuplicates ? newCount : payload.providerCount;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SummaryCard(
                providerCount: payload.providerCount,
                customCategoryCount: payload.customCategoryCount,
                duplicateCount: duplicateIds.length,
              ),
              if (duplicateIds.isNotEmpty) ...[
                const SizedBox(height: 12),
                SwitchListTile(
                  title: const Text('Skip already-existing providers'),
                  subtitle: Text(
                      '${duplicateIds.length} provider${duplicateIds.length == 1 ? '' : 's'} already on this device'),
                  value: skipDuplicates,
                  onChanged: onSkipChanged,
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'Providers in this backup',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
              const SizedBox(height: 8),
              ...payload.providers.map((p) {
                final isDuplicate = duplicateIds.contains(p.id);
                final willSkip = isDuplicate && skipDuplicates;
                return ListTile(
                  dense: true,
                  leading: Icon(
                    willSkip
                        ? Icons.remove_circle_outline
                        : Icons.check_circle_outline,
                    color: willSkip
                        ? Theme.of(context).colorScheme.outline
                        : Theme.of(context).colorScheme.primary,
                    size: 20,
                  ),
                  title: Text(
                    p.name,
                    style: willSkip
                        ? TextStyle(
                            color: Theme.of(context).colorScheme.outline)
                        : null,
                  ),
                  subtitle: isDuplicate
                      ? Text(
                          'Already on this device',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                  color:
                                      Theme.of(context).colorScheme.outline),
                        )
                      : null,
                  trailing: p.primaryPhone != null
                      ? Text(p.primaryPhone!,
                          style: Theme.of(context).textTheme.bodySmall)
                      : null,
                );
              }),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: FilledButton(
            onPressed: restoring || willRestoreCount == 0 ? null : onRestore,
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52)),
            child: restoring
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : Text(willRestoreCount == 0
                    ? 'Nothing to restore'
                    : 'Restore $willRestoreCount provider${willRestoreCount == 1 ? '' : 's'}'),
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final int providerCount;
  final int customCategoryCount;
  final int duplicateCount;

  const _SummaryCard({
    required this.providerCount,
    required this.customCategoryCount,
    required this.duplicateCount,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.backup,
                    color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text('Backup contents',
                    style: Theme.of(context).textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: 12),
            _InfoRow(
                icon: Icons.people_outline,
                label:
                    '$providerCount provider${providerCount == 1 ? '' : 's'}'),
            if (customCategoryCount > 0)
              _InfoRow(
                  icon: Icons.folder_outlined,
                  label:
                      '$customCategoryCount custom categor${customCategoryCount == 1 ? 'y' : 'ies'}'),
            if (duplicateCount > 0)
              _InfoRow(
                  icon: Icons.info_outline,
                  label: '$duplicateCount already on this device',
                  color: Theme.of(context).colorScheme.secondary),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  const _InfoRow({required this.icon, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.onSurface;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 16, color: c),
          const SizedBox(width: 8),
          Text(label,
              style:
                  Theme.of(context).textTheme.bodyMedium?.copyWith(color: c)),
        ],
      ),
    );
  }
}
