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

class ReceivePreviewScreen extends ConsumerStatefulWidget {
  const ReceivePreviewScreen({super.key});

  @override
  ConsumerState<ReceivePreviewScreen> createState() =>
      _ReceivePreviewScreenState();
}

class _ReceivePreviewScreenState extends ConsumerState<ReceivePreviewScreen> {
  BharosaProviderPayloadV1? _payload;
  ValidationError? _error;
  ServiceProvider? _duplicate;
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
        _error = const NotBharosaFormat();
        _loaded = true;
      });
      return;
    }

    final result = const BharosaFileReader(BharosaFileValidator()).read(bytes);
    switch (result) {
      case ReadSuccess(:final envelope):
        if (envelope.type == 'list') {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) context.pushReplacement('/receive-list');
          });
          return;
        }
        if (envelope.type != 'provider') {
          setState(() {
            _error = UnknownType(envelope.type);
            _loaded = true;
          });
          return;
        }
        final payload =
            BharosaProviderPayloadV1.fromJson(envelope.payload);
        ServiceProvider? duplicate;
        if (payload.primaryPhone != null) {
          final repo = ref.read(providerRepositoryProvider);
          final normalized =
              payload.primaryPhone!.replaceAll(RegExp(r'\D'), '');
          final dupes = await repo.findByPhone(normalized);
          if (dupes.isNotEmpty) duplicate = dupes.first;
        }
        if (!mounted) return;
        setState(() {
          _payload = payload;
          _duplicate = duplicate;
          _loaded = true;
        });
      case ReadFailure(:final error):
        if (!mounted) return;
        setState(() {
          _error = error;
          _loaded = true;
        });
    }
  }

  Future<void> _import({bool updateExisting = false}) async {
    final payload = _payload;
    if (payload == null) return;
    setState(() => _saving = true);

    try {
      final repo = ref.read(providerRepositoryProvider);
      final now = DateTime.now().millisecondsSinceEpoch;

      if (updateExisting && _duplicate != null) {
        await repo.save(_duplicate!.copyWith(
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
        final newId = ServiceProvider.newId();
        final resolvedCategory = _predefinedCategoryIds.contains(payload.categoryId)
            ? payload.categoryId
            : 'other';
        await repo.save(ServiceProvider(
          id: newId,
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
        if (payload.recommendedByName != null) {
          await repo.saveRecommendation(Recommendation(
            id: Recommendation.newId(),
            providerId: newId,
            recommenderType: _parseType(payload.recommenderType),
            recommenderName: payload.recommendedByName,
            createdAt: now,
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

  RecommenderType _parseType(String? raw) {
    return RecommenderType.values.firstWhere(
      (t) => t.name == raw,
      orElse: () => RecommenderType.person,
    );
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

    final error = _error;
    if (error != null) {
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
                Text(
                  _errorMessage(error),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _cancel,
                  child: const Text('Go Home'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final payload = _payload!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import Provider'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: _cancel,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_duplicate != null)
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber,
                        color: Theme.of(context).colorScheme.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Duplicate found: "${_duplicate!.name}" has the same phone number.',
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.onErrorContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (_duplicate != null) const SizedBox(height: 12),
          Text(payload.name,
              style: Theme.of(context).textTheme.headlineSmall),
          if (payload.categoryName != null)
            Text(payload.categoryName!,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Colors.grey)),
          const SizedBox(height: 16),
          if (payload.primaryPhone != null)
            _InfoRow(Icons.phone, payload.primaryPhone!),
          if (payload.secondaryPhone != null)
            _InfoRow(Icons.phone_outlined, '${payload.secondaryPhone!} (alt)'),
          if (payload.locationText != null)
            _InfoRow(Icons.location_on, payload.locationText!),
          if (payload.priceNote != null)
            _InfoRow(Icons.currency_rupee, payload.priceNote!),
          if (payload.notes != null) _InfoRow(Icons.notes, payload.notes!),
          if (payload.recommendedByName != null)
            _InfoRow(Icons.person, 'Recommended by ${payload.recommendedByName!}'),
          const SizedBox(height: 32),
          if (_duplicate != null) ...[
            FilledButton(
              onPressed: _saving ? null : () => _import(updateExisting: true),
              child: const Text('Update Existing Entry'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _saving ? null : () => _import(),
              child: const Text('Save as New'),
            ),
          ] else
            FilledButton.icon(
              onPressed: _saving ? null : () => _import(),
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download),
              label: const Text('Import Provider'),
            ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _saving ? null : _cancel,
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  String _errorMessage(ValidationError error) => switch (error) {
        FileTooLarge() => 'This file is too large to import (max 500 KB).',
        NotBharosaFormat() => 'This file is not a valid Bharosa Hai (.bh) file.',
        MalformedJson() => 'The file contents are corrupted or malformed.',
        UnsupportedVersion(:final found) =>
          'This file was created with a newer version of the app (v$found). Please update Bharosa Hai.',
        UnknownType(:final found) =>
          'Unsupported file type: "$found". Only single-provider files are supported.',
        MissingRequiredField(:final field) =>
          'The file is missing required data: $field.',
      };
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
