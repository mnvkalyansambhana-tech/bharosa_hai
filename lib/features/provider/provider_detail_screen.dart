import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/di/providers.dart';
import '../../core/domain/entities/provider.dart' hide Recommendation, RecommenderType;

class ProviderDetailScreen extends ConsumerWidget {
  final String providerId;
  const ProviderDetailScreen({super.key, required this.providerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(providerRepositoryProvider);

    return FutureBuilder<ServiceProvider?>(
      future: repo.findById(providerId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final provider = snapshot.data;
        if (provider == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Provider not found.')),
          );
        }
        return _ProviderDetailView(provider: provider);
      },
    );
  }
}

class _ProviderDetailView extends ConsumerWidget {
  final ServiceProvider provider;
  const _ProviderDetailView({required this.provider});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(providerRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(provider.name),
        actions: [
          IconButton(
            icon: Icon(
              provider.favorite ? Icons.star : Icons.star_border,
              color: provider.favorite ? Colors.amber : null,
            ),
            onPressed: () async {
              await repo.save(provider.copyWith(
                favorite: !provider.favorite,
                updatedAt: DateTime.now().millisecondsSinceEpoch,
              ));
            },
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => context.push(
              '/category/${provider.categoryId}/provider/${provider.id}/share',
            ),
            tooltip: 'Share',
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push(
              '/category/${provider.categoryId}/provider/${provider.id}/edit',
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') {
                _confirmDelete(context, ref);
              } else if (value == 'move') {
                _moveToCategory(context, ref);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'move', child: Text('Move to category')),
              PopupMenuItem(
                value: 'delete',
                child: Text('Delete', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (provider.primaryPhone != null) ...[
            _ActionRow(
              icon: Icons.phone,
              label: provider.primaryPhone!,
              onCall: () => _call(context, provider.primaryPhone!, ref),
              onWhatsApp: provider.whatsapp
                  ? () => _whatsApp(context, provider.primaryPhone!, ref)
                  : null,
              onSms: () => _sms(provider.primaryPhone!, ref),
            ),
            const Divider(),
          ],
          if (provider.secondaryPhone != null) ...[
            _ActionRow(
              icon: Icons.phone,
              label: '${provider.secondaryPhone!} (alt)',
              onCall: () => _call(context, provider.secondaryPhone!, ref),
              onWhatsApp: null,
              onSms: () => _sms(provider.secondaryPhone!, ref),
            ),
            const Divider(),
          ],
          if (provider.locationText != null)
            _InfoTile(
                icon: Icons.location_on,
                label: 'Location',
                value: provider.locationText!),
          if (provider.priceNote != null)
            _InfoTile(
                icon: Icons.currency_rupee,
                label: 'Pricing',
                value: provider.priceNote!),
          if (provider.notes != null)
            _InfoTile(
                icon: Icons.notes, label: 'Notes', value: provider.notes!),
          if (provider.personalRating != null)
            _InfoTile(
                icon: Icons.star_rate,
                label: 'Your rating',
                value: '${provider.personalRating}/5'),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => _recordVisit(context, ref),
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Record visit'),
          ),
        ],
      ),
    );
  }

  Future<void> _call(BuildContext context, String phone, WidgetRef ref) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
      await ref.read(providerRepositoryProvider).incrementUsage(provider.id);
    }
  }

  Future<void> _whatsApp(
      BuildContext context, String phone, WidgetRef ref) async {
    final clean = phone.replaceAll(RegExp(r'\D'), '');
    final uri = Uri.parse('whatsapp://send?phone=$clean');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      await ref.read(providerRepositoryProvider).incrementUsage(provider.id);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('WhatsApp is not installed on this device.'),
        ),
      );
    }
  }

  Future<void> _sms(String phone, WidgetRef ref) async {
    final uri = Uri(scheme: 'sms', path: phone);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _recordVisit(BuildContext context, WidgetRef ref) async {
    await ref.read(providerRepositoryProvider).incrementUsage(provider.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Visit recorded for ${provider.name}.')),
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete provider?'),
        content: Text('This will remove ${provider.name} from your list.'),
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
    );
    if (confirmed == true && context.mounted) {
      await ref.read(providerRepositoryProvider).delete(provider.id);
      if (context.mounted) context.pop();
    }
  }

  Future<void> _moveToCategory(BuildContext context, WidgetRef ref) async {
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
              if (cat.id == provider.categoryId) return const SizedBox.shrink();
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
      if (context.mounted) context.go('/home');
    }
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onCall;
  final VoidCallback? onWhatsApp;
  final VoidCallback onSms;

  const _ActionRow({
    required this.icon,
    required this.label,
    required this.onCall,
    required this.onWhatsApp,
    required this.onSms,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 12),
        Expanded(child: Text(label)),
        IconButton(
          icon: const Icon(Icons.call, color: Colors.green),
          onPressed: onCall,
          tooltip: 'Call',
        ),
        if (onWhatsApp != null)
          IconButton(
            icon: const Icon(Icons.chat, color: Color(0xFF25D366)),
            onPressed: onWhatsApp,
            tooltip: 'WhatsApp',
          ),
        IconButton(
          icon: const Icon(Icons.sms),
          onPressed: onSms,
          tooltip: 'SMS',
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoTile(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.grey,
                        )),
                Text(value, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
