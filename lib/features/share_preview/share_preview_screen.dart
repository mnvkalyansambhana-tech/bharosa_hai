import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';
import '../../core/domain/entities/provider.dart';
import '../../core/domain/entities/settings.dart';
import '../../core/sharing/builder/share_payload_builder.dart';
import '../../core/sharing/filename/file_name_sanitizer.dart';
import '../../core/sharing/writer/bharosa_file_writer.dart';
import '../../platform/share_sheet/share_sheet.dart';

class SharePreviewScreen extends ConsumerStatefulWidget {
  final String providerId;
  final String categoryId;

  const SharePreviewScreen({
    super.key,
    required this.providerId,
    required this.categoryId,
  });

  @override
  ConsumerState<SharePreviewScreen> createState() => _SharePreviewScreenState();
}

class _SharePreviewScreenState extends ConsumerState<SharePreviewScreen> {
  ServiceProvider? _provider;
  Recommendation? _recommendation;
  String? _categoryName;
  ShareSettings _settings = const ShareSettings();
  bool _loading = true;
  bool _sharing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final provRepo = ref.read(providerRepositoryProvider);
      final settingsRepo = ref.read(settingsRepositoryProvider);
      final catRepo = ref.read(categoryRepositoryProvider);

      final provider = await provRepo.findById(widget.providerId);
      if (provider == null) {
        setState(() {
          _error = 'Provider not found.';
          _loading = false;
        });
        return;
      }

      final recommendation =
          await provRepo.findRecommendationByProvider(provider.id);

      final categories = await catRepo.watchAll().first;
      final category = categories.where((c) => c.id == provider.categoryId);
      final catName = category.isNotEmpty ? category.first.name : null;

      final shareSettings = await settingsRepo.watchShareSettings().first;

      if (!mounted) return;
      setState(() {
        _provider = provider;
        _recommendation = recommendation;
        _categoryName = catName;
        _settings = shareSettings;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load provider.';
        _loading = false;
      });
    }
  }

  Future<void> _share() async {
    final provider = _provider;
    if (provider == null) return;
    setState(() => _sharing = true);
    try {
      final envelope = SharePayloadBuilder(_settings).buildProvider(
        provider,
        categoryName: _categoryName,
        recommendation: _recommendation,
      );
      final filename = FileNameSanitizer.sanitize(provider.name);
      final file = await const BharosaFileWriter().write(envelope, filename);
      await ShareSheet.shareFile(file);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Share failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Share')),
        body: Center(child: Text(_error!)),
      );
    }
    final provider = _provider!;
    return Scaffold(
      appBar: AppBar(title: const Text('Share Preview')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(provider.name,
                    style: Theme.of(context).textTheme.headlineSmall),
                if (_categoryName != null)
                  Text(_categoryName!,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.grey)),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              'Choose what to share',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ),
          if (provider.primaryPhone != null)
            _Toggle(
              label: 'Phone number',
              subtitle: provider.primaryPhone!,
              value: _settings.includePhone,
              onChanged: (v) =>
                  setState(() => _settings = _settings.copyWith(includePhone: v)),
            ),
          if (provider.priceNote != null)
            _Toggle(
              label: 'Pricing note',
              subtitle: provider.priceNote!,
              value: _settings.includePrice,
              onChanged: (v) =>
                  setState(() => _settings = _settings.copyWith(includePrice: v)),
            ),
          if (provider.locationText != null)
            _Toggle(
              label: 'Location',
              subtitle: provider.locationText!,
              value: _settings.includeLocation,
              onChanged: (v) =>
                  setState(() => _settings = _settings.copyWith(includeLocation: v)),
            ),
          if (provider.notes != null)
            _Toggle(
              label: 'Notes',
              subtitle: provider.notes!,
              value: _settings.includeNotes,
              onChanged: (v) =>
                  setState(() => _settings = _settings.copyWith(includeNotes: v)),
            ),
          if (_recommendation?.recommenderName != null)
            _Toggle(
              label: 'Recommended by',
              subtitle: _recommendation!.recommenderName!,
              value: _settings.includeRecommender,
              onChanged: (v) => setState(
                  () => _settings = _settings.copyWith(includeRecommender: v)),
            ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FilledButton.icon(
              onPressed: _sharing ? null : _share,
              icon: _sharing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.share),
              label: const Text('Share .bh file'),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _Toggle({
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(label),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      value: value,
      onChanged: onChanged,
    );
  }
}
