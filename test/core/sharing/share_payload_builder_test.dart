import 'package:flutter_test/flutter_test.dart';
import 'package:bharosa_hai/core/domain/entities/provider.dart';
import 'package:bharosa_hai/core/domain/entities/settings.dart';
import 'package:bharosa_hai/core/sharing/builder/share_payload_builder.dart';
import 'package:bharosa_hai/core/sharing/schema/v1/bharosa_envelope.dart';

ServiceProvider _provider({
  String? phone = '9876543210',
  String? notes = 'Good worker',
  String? price = '₹500',
  String? location = 'Sector 7',
}) {
  final now = DateTime.now().millisecondsSinceEpoch;
  return ServiceProvider(
    id: 'test-id',
    name: 'Rajesh Kumar',
    categoryId: 'plumbing',
    primaryPhone: phone,
    notes: notes,
    priceNote: price,
    locationText: location,
    personalRating: 5,
    usageCount: 3,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('SharePayloadBuilder', () {
    test('includes all fields when all settings are true', () {
      const settings = ShareSettings(
        includePhone: true,
        includeNotes: true,
        includePrice: true,
        includeLocation: true,
        includeRecommender: true,
      );
      final envelope = SharePayloadBuilder(settings).buildProvider(_provider());
      final payload = BharosaProviderPayloadV1.fromJson(envelope.payload);

      expect(payload.primaryPhone, '9876543210');
      expect(payload.notes, 'Good worker');
      expect(payload.priceNote, '₹500');
      expect(payload.locationText, 'Sector 7');
    });

    test('excludes phone when includePhone is false', () {
      const settings = ShareSettings(includePhone: false);
      final envelope = SharePayloadBuilder(settings).buildProvider(_provider());
      final payload = BharosaProviderPayloadV1.fromJson(envelope.payload);

      expect(payload.primaryPhone, isNull);
      expect(payload.secondaryPhone, isNull);
    });

    test('excludes notes when includeNotes is false', () {
      const settings = ShareSettings(includeNotes: false);
      final envelope = SharePayloadBuilder(settings).buildProvider(_provider());
      final payload = BharosaProviderPayloadV1.fromJson(envelope.payload);
      expect(payload.notes, isNull);
    });

    test('never includes personalRating (hard exclusion)', () {
      const settings = ShareSettings();
      final envelope = SharePayloadBuilder(settings).buildProvider(_provider());
      expect(envelope.payload.containsKey('personalRating'), isFalse);
    });

    test('never includes usageCount (hard exclusion)', () {
      const settings = ShareSettings();
      final envelope = SharePayloadBuilder(settings).buildProvider(_provider());
      expect(envelope.payload.containsKey('usageCount'), isFalse);
    });

    test('never includes privateNotes (hard exclusion)', () {
      const settings = ShareSettings();
      final envelope = SharePayloadBuilder(settings).buildProvider(_provider());
      expect(envelope.payload.containsKey('privateNotes'), isFalse);
    });

    test('envelope version is 1', () {
      const settings = ShareSettings();
      final envelope = SharePayloadBuilder(settings).buildProvider(_provider());
      expect(envelope.version, 1);
      expect(envelope.type, 'provider');
    });
  });
}
