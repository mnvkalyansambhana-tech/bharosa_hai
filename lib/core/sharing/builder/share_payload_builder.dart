import '../../domain/entities/provider.dart';
import '../../domain/entities/settings.dart';
import '../schema/v1/bharosa_envelope.dart';

class SharePayloadBuilder {
  final ShareSettings settings;

  const SharePayloadBuilder(this.settings);

  BharosaEnvelope buildList(
    List<ServiceProvider> providers, {
    String? categoryId,
    String? categoryName,
  }) {
    final payloads = providers.map((p) => BharosaProviderPayloadV1(
          id: p.id,
          name: p.name,
          categoryId: p.categoryId,
          primaryPhone: settings.includePhone ? p.primaryPhone : null,
          secondaryPhone: settings.includePhone ? p.secondaryPhone : null,
          whatsapp: p.whatsapp,
          notes: settings.includeNotes ? p.notes : null,
          priceNote: settings.includePrice ? p.priceNote : null,
          locationText: settings.includeLocation ? p.locationText : null,
          address: settings.includeLocation ? p.address : null,
          tags: p.tags,
        ).toJson()).toList();

    final listPayload = BharosaListPayloadV1(
      categoryId: categoryId ??
          (providers.isNotEmpty ? providers.first.categoryId : 'other'),
      categoryName: categoryName,
      providers: payloads,
    );

    return BharosaEnvelope(
      version: BharosaEnvelope.currentVersion,
      type: 'list',
      payload: listPayload.toJson(),
      exportedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }

  BharosaEnvelope buildProvider(
    ServiceProvider provider, {
    String? categoryName,
    Recommendation? recommendation,
  }) {
    final payload = BharosaProviderPayloadV1(
      id: provider.id,
      name: provider.name,
      categoryId: provider.categoryId,
      categoryName: categoryName,
      primaryPhone: settings.includePhone ? provider.primaryPhone : null,
      secondaryPhone: settings.includePhone ? provider.secondaryPhone : null,
      whatsapp: provider.whatsapp,
      notes: settings.includeNotes ? provider.notes : null,
      priceNote: settings.includePrice ? provider.priceNote : null,
      locationText: settings.includeLocation ? provider.locationText : null,
      address: settings.includeLocation ? provider.address : null,
      tags: provider.tags,
      recommendedByName:
          settings.includeRecommender ? recommendation?.recommenderName : null,
      recommenderType: settings.includeRecommender
          ? recommendation?.recommenderType.name
          : null,
    );

    return BharosaEnvelope(
      version: BharosaEnvelope.currentVersion,
      type: 'provider',
      payload: payload.toJson(),
      exportedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }
}
