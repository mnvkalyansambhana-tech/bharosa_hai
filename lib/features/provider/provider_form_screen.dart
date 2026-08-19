import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/providers.dart';
import '../../core/domain/entities/provider.dart';

class ProviderFormScreen extends ConsumerStatefulWidget {
  final String categoryId;
  final String? providerId;

  const ProviderFormScreen({
    super.key,
    required this.categoryId,
    this.providerId,
  });

  @override
  ConsumerState<ProviderFormScreen> createState() => _ProviderFormScreenState();
}

class _ProviderFormScreenState extends ConsumerState<ProviderFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name = TextEditingController();
  late final TextEditingController _primaryPhone = TextEditingController();
  late final TextEditingController _secondaryPhone = TextEditingController();
  late final TextEditingController _notes = TextEditingController();
  late final TextEditingController _privateNotes = TextEditingController();
  late final TextEditingController _priceNote = TextEditingController();
  late final TextEditingController _locationText = TextEditingController();
  late final TextEditingController _address = TextEditingController();
  late final TextEditingController _recommenderName = TextEditingController();
  late final TextEditingController _recommendationNote = TextEditingController();

  bool _whatsapp = false;
  bool _favorite = false;
  int? _personalRating;
  RecommenderType _recommenderType = RecommenderType.person;
  bool _loading = false;
  ServiceProvider? _existing;

  @override
  void initState() {
    super.initState();
    if (widget.providerId != null) _loadExisting();
  }

  Future<void> _loadExisting() async {
    final p = await ref
        .read(providerRepositoryProvider)
        .findById(widget.providerId!);
    if (p == null || !mounted) return;
    setState(() {
      _existing = p;
      _name.text = p.name;
      _primaryPhone.text = p.primaryPhone ?? '';
      _secondaryPhone.text = p.secondaryPhone ?? '';
      _notes.text = p.notes ?? '';
      _privateNotes.text = p.privateNotes ?? '';
      _priceNote.text = p.priceNote ?? '';
      _locationText.text = p.locationText ?? '';
      _address.text = p.address ?? '';
      _whatsapp = p.whatsapp;
      _favorite = p.favorite;
      _personalRating = p.personalRating;
    });
  }

  @override
  void dispose() {
    for (final c in [
      _name, _primaryPhone, _secondaryPhone, _notes, _privateNotes,
      _priceNote, _locationText, _address, _recommenderName, _recommendationNote,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.providerId != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Provider' : 'Add Provider')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Name *',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _primaryPhone,
              decoration: const InputDecoration(
                labelText: 'Primary phone',
                border: OutlineInputBorder(),
                prefixText: '+91 ',
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('Available on WhatsApp'),
              value: _whatsapp,
              onChanged: (v) => setState(() => _whatsapp = v),
              contentPadding: EdgeInsets.zero,
            ),
            TextFormField(
              controller: _secondaryPhone,
              decoration: const InputDecoration(
                labelText: 'Secondary phone',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationText,
              decoration: const InputDecoration(
                labelText: 'Area / Location',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _priceNote,
              decoration: const InputDecoration(
                labelText: 'Pricing note',
                border: OutlineInputBorder(),
                hintText: 'e.g. ₹300–500 per visit',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              decoration: const InputDecoration(
                labelText: 'Notes (shareable)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _privateNotes,
              decoration: const InputDecoration(
                labelText: 'Private notes (never shared)',
                border: OutlineInputBorder(),
                helperText: 'Only visible to you',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            _RatingPicker(
              value: _personalRating,
              onChanged: (v) => setState(() => _personalRating = v),
            ),
            SwitchListTile(
              title: const Text('Mark as favourite'),
              value: _favorite,
              onChanged: (v) => setState(() => _favorite = v),
              contentPadding: EdgeInsets.zero,
            ),
            if (!isEdit) ...[
              const Divider(),
              const Text('Recommended by',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<RecommenderType>(
                value: _recommenderType,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: RecommenderType.values
                    .map((t) => DropdownMenuItem(
                          value: t,
                          child: Text(_recommenderLabel(t)),
                        ))
                    .toList(),
                onChanged: (v) =>
                    setState(() => _recommenderType = v ?? RecommenderType.person),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _recommenderName,
                decoration: const InputDecoration(
                  labelText: 'Recommender name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _recommendationNote,
                decoration: const InputDecoration(
                  labelText: 'Recommendation note',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _loading ? null : _save,
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isEdit ? 'Save changes' : 'Add provider'),
            ),
          ],
        ),
      ),
    );
  }

  String _recommenderLabel(RecommenderType t) => switch (t) {
        RecommenderType.self => 'Myself',
        RecommenderType.person => 'A person',
        RecommenderType.community => 'Community',
        RecommenderType.curator => 'Curator',
      };

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final repo = ref.read(providerRepositoryProvider);
      final isEdit = _existing != null;

      final provider = ServiceProvider(
        id: _existing?.id ?? ServiceProvider.newId(),
        name: _name.text.trim(),
        categoryId: widget.categoryId,
        primaryPhone: _primaryPhone.text.trim().isEmpty
            ? null
            : _primaryPhone.text.trim(),
        secondaryPhone: _secondaryPhone.text.trim().isEmpty
            ? null
            : _secondaryPhone.text.trim(),
        whatsapp: _whatsapp,
        notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        privateNotes: _privateNotes.text.trim().isEmpty
            ? null
            : _privateNotes.text.trim(),
        priceNote:
            _priceNote.text.trim().isEmpty ? null : _priceNote.text.trim(),
        locationText: _locationText.text.trim().isEmpty
            ? null
            : _locationText.text.trim(),
        address:
            _address.text.trim().isEmpty ? null : _address.text.trim(),
        favorite: _favorite,
        personalRating: _personalRating,
        usageCount: _existing?.usageCount ?? 0,
        createdAt: _existing?.createdAt ?? now,
        updatedAt: now,
      );

      await repo.save(provider);

      if (!isEdit) {
        final recName = _recommenderName.text.trim();
        final recNote = _recommendationNote.text.trim();
        if (recName.isNotEmpty || recNote.isNotEmpty) {
          await repo.saveRecommendation(Recommendation(
            id: Recommendation.newId(),
            providerId: provider.id,
            recommenderType: _recommenderType,
            recommenderName: recName.isEmpty ? null : recName,
            note: recNote.isEmpty ? null : recNote,
            createdAt: now,
          ));
        }
      }

      if (mounted) context.pop();
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save provider. Please try again.')),
        );
      }
    }
  }
}

class _RatingPicker extends StatelessWidget {
  final int? value;
  final ValueChanged<int?> onChanged;
  const _RatingPicker({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text('Personal rating'),
        const Spacer(),
        for (var i = 1; i <= 5; i++)
          IconButton(
            icon: Icon(
              i <= (value ?? 0) ? Icons.star : Icons.star_border,
              color: Colors.amber,
              size: 28,
            ),
            onPressed: () => onChanged(value == i ? null : i),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
      ],
    );
  }
}
