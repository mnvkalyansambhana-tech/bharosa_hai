import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/providers.dart';
import '../../core/domain/entities/provider.dart' hide Recommendation;

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stream = ref.watch(providerRepositoryProvider).watchFavorites();

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: StreamBuilder<List<ServiceProvider>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final providers = snapshot.data ?? [];
          if (providers.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_border, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No favorites yet.'),
                  SizedBox(height: 8),
                  Text(
                    'Tap the star on any provider to add it here.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            itemCount: providers.length,
            itemBuilder: (context, i) {
              final p = providers[i];
              return ListTile(
                leading: Semantics(
                  label: p.name,
                  child: CircleAvatar(
                    child: Text(p.name[0].toUpperCase()),
                  ),
                ),
                title: Text(p.name),
                subtitle: p.primaryPhone != null ? Text(p.primaryPhone!) : null,
                trailing: const Icon(Icons.star, color: Colors.amber, size: 18),
                onTap: () => context.push(
                  '/category/${p.categoryId}/provider/${p.id}',
                ),
              );
            },
          );
        },
      ),
    );
  }
}
