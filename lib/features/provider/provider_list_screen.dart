import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/providers.dart';
import '../../core/domain/entities/provider.dart' hide Recommendation;
import '../../core/sharing/builder/share_payload_builder.dart';
import '../../core/sharing/writer/bharosa_file_writer.dart';
import '../../platform/share_sheet/share_sheet.dart';

class ProviderListScreen extends ConsumerWidget {
  final String categoryId;
  final String categoryName;

  const ProviderListScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stream = ref
        .watch(providerRepositoryProvider)
        .watchByCategory(categoryId);

    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Share list',
            onPressed: () => _shareList(context, ref),
          ),
        ],
      ),
      body: StreamBuilder<List<ServiceProvider>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final providers = snapshot.data ?? [];
          if (providers.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.people_outline, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'No providers yet.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: () =>
                        context.push('/category/$categoryId/add'),
                    icon: const Icon(Icons.add),
                    label: const Text('Add provider'),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            itemCount: providers.length,
            itemBuilder: (context, i) => _ProviderTile(
              provider: providers[i],
              categoryId: categoryId,
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/category/$categoryId/add'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _shareList(BuildContext context, WidgetRef ref) async {
    final providers = await ref
        .read(providerRepositoryProvider)
        .watchByCategory(categoryId)
        .first;
    if (providers.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No providers to share.')),
        );
      }
      return;
    }

    final settings =
        await ref.read(settingsRepositoryProvider).watchShareSettings().first;
    final envelope =
        SharePayloadBuilder(settings).buildList(
      providers,
      categoryId: categoryId,
      categoryName: categoryName.isNotEmpty ? categoryName : null,
    );
    final safeName = categoryName
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(RegExp(r'\s+'), '_')
        .toLowerCase();
    final file = await const BharosaFileWriter()
        .write(envelope, '${safeName.isEmpty ? 'list' : safeName}.bh');
    await ShareSheet.shareFile(file);
  }
}

class _ProviderTile extends ConsumerWidget {
  final ServiceProvider provider;
  final String categoryId;
  const _ProviderTile({required this.provider, required this.categoryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dismissible(
      key: ValueKey(provider.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) => showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Delete provider?'),
          content: Text('Remove ${provider.name} from your list?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      ),
      onDismissed: (_) =>
          ref.read(providerRepositoryProvider).delete(provider.id),
      child: ListTile(
        leading: Semantics(
          label: provider.name,
          child: CircleAvatar(
            child: Text(provider.name[0].toUpperCase()),
          ),
        ),
        title: Text(provider.name),
        subtitle: provider.primaryPhone != null
            ? Text(provider.primaryPhone!)
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (provider.favorite)
              const Icon(Icons.star, color: Colors.amber, size: 18),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'move') _moveProvider(context, ref);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'move', child: Text('Move to category')),
              ],
            ),
          ],
        ),
        onTap: () => context.push(
          '/category/$categoryId/provider/${provider.id}',
        ),
      ),
    );
  }

  Future<void> _moveProvider(BuildContext context, WidgetRef ref) async {
    final categories =
        await ref.read(categoryRepositoryProvider).watchAll().first;
    if (!context.mounted) return;
    final selectedId = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Move to category'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: categories.length,
            itemBuilder: (_, i) {
              final cat = categories[i];
              if (cat.id == categoryId) return const SizedBox.shrink();
              return ListTile(
                leading: Text(cat.icon ?? '📋'),
                title: Text(cat.name),
                onTap: () => Navigator.pop(ctx, cat.id),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
    if (selectedId != null && context.mounted) {
      await ref.read(providerRepositoryProvider).save(
            provider.copyWith(
              categoryId: selectedId,
              updatedAt: DateTime.now().millisecondsSinceEpoch,
            ),
          );
    }
  }
}
