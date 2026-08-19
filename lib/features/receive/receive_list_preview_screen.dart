import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/providers.dart';
import '../../core/domain/entities/provider.dart';
import '../../core/sharing/reader/bharosa_file_reader.dart';
import '../../core/sharing/schema/v1/bharosa_envelope.dart';
import '../../core/sharing/validator/bharosa_file_validator.dart';

const _predefinedCategoryIds = {
  'plumbing', 'electrical', 'carpentry', 'painting', 'ac_repair',
  'cleaning', 'pest_control', 'masonry', 'movers', 'driver',
  'cook', 'security', 'gardening', 'internet', 'other',
};

class ReceiveListPreviewScreen extends ConsumerStatefulWidget {
  const ReceiveListPreviewScreen({super.key});

  @override
  ConsumerState<ReceiveListPreviewScreen> createState() =>
      _ReceiveListPreviewScreenState();
}

class _ReceiveListPreviewScreenState
    extends ConsumerState<ReceiveListPreviewScreen> {
  BharosaListPayloadV1? _listPayload;
  String? _errorMessage;
  Set<int> _selected = {};
  bool _loaded = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _parse();
  }

  Future<void> _parse() async {
    final bytes = ref.read(incomingFileProvider);
    if (bytes == null) {
      setState(() {
        _errorMessage = 'No file data found.';
        _loaded = true;
      });
      return;
    }

    final result = const BharosaFileReader(BharosaFileValidator()).read(bytes);
    switch (result) {
      case ReadSuccess(:final envelope):
        try {
          final listPayload = BharosaListPayloadV1.fromJson(envelope.payload);
          if (!mounted) return;
          setState(() {
            _listPayload = listPayload;
            _selected = Set.from(
                List.generate(listPayload.providers.length, (i) => i));
            _loaded = true;
          });
        } catch (_) {
          if (!mounted) return;
          setState(() {
            _errorMessage = 'Could not read the provider list in this file.';
            _loaded = true;
          });
        }
      case ReadFailure():
        if (!mounted) return;
        setState(() {
          _errorMessage = 'Could not read this file.';
          _loaded = true;
        });
    }
  }

  Future<void> _import() async {
    final listPayload = _listPayload;
    if (listPayload == null) return;
    setState(() => _saving = true);

    try {
      final repo = ref.read(providerRepositoryProvider);
      final now = DateTime.now().millisecondsSinceEpoch;

      for (final i in _selected) {
        final payload =
            BharosaProviderPayloadV1.fromJson(listPayload.providers[i]);
        final resolvedCategory =
            _predefinedCategoryIds.contains(payload.categoryId)
                ? payload.categoryId
                : 'other';

        ServiceProvider? duplicate;
        if (payload.primaryPhone != null) {
          final normalized =
              payload.primaryPhone!.replaceAll(RegExp(r'\D'), '');
          final dupes = await repo.findByPhone(normalized);
          if (dupes.isNotEmpty) duplicate = dupes.first;
        }

        if (duplicate != null) {
          await repo.save(duplicate.copyWith(
            name: payload.name,
            primaryPhone: payload.primaryPhone,
            secondaryPhone: payload.secondaryPhone,
            notes: payload.notes,
            priceNote: payload.priceNote,
            locationText: payload.locationText,
            address: payload.address,
            updatedAt: now,
          ));
        } else {
          await repo.save(ServiceProvider(
            id: ServiceProvider.newId(),
            name: payload.name,
            categoryId: resolvedCategory,
            primaryPhone: payload.primaryPhone,
            secondaryPhone: payload.secondaryPhone,
            whatsapp: payload.whatsapp,
            notes: payload.notes,
            priceNote: payload.priceNote,
            locationText: payload.locationText,
            address: payload.address,
            tags: payload.tags,
            createdAt: now,
            updatedAt: now,
          ));
        }
      }

      if (!mounted) return;
      ref.read(incomingFileProvider.notifier).state = null;
      context.go('/home');
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Import failed: $e')),
      );
    }
  }

  void _cancel() {
    ref.read(incomingFileProvider.notifier).state = null;
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Import')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(_errorMessage!, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                FilledButton(
                    onPressed: _cancel, child: const Text('Go Home')),
              ],
            ),
          ),
        ),
      );
    }

    final payload = _listPayload!;
    final title = payload.categoryName ?? 'Import List';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: _cancel,
        ),
        actions: [
          TextButton(
            onPressed: _saving || _selected.isEmpty ? null : _import,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text('Import (${_selected.length})'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Text(
                  '${payload.providers.length} providers',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => setState(() {
                    _selected = Set.from(
                      List.generate(payload.providers.length, (i) => i),
                    );
                  }),
                  child: const Text('Select all'),
                ),
                TextButton(
                  onPressed: () => setState(() => _selected = {}),
                  child: const Text('None'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: payload.providers.length,
              itemBuilder: (context, i) {
                final p =
                    BharosaProviderPayloadV1.fromJson(payload.providers[i]);
                return CheckboxListTile(
                  value: _selected.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      _selected.add(i);
                    } else {
                      _selected.remove(i);
                    }
                  }),
                  title: Text(p.name),
                  subtitle: p.primaryPhone != null ? Text(p.primaryPhone!) : null,
                  secondary: CircleAvatar(
                    child: Text(p.name[0].toUpperCase()),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
