import '../schema/v1/bharosa_backup_payload_v1.dart';
import '../schema/v1/bharosa_envelope.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/repositories/provider_repository.dart';

class BackupPayloadBuilder {
  final CategoryRepository _categoryRepo;
  final ServiceProviderRepository _providerRepo;

  const BackupPayloadBuilder(this._categoryRepo, this._providerRepo);

  Future<BharosaEnvelope> build() async {
    final categories = await _categoryRepo.getAll();
    final providers = await _providerRepo.getAll();
    final recommendations = await _providerRepo.getAllRecommendations();

    final recByProvider = {for (final r in recommendations) r.providerId: r};

    final backupCategories =
        categories.map(BackupCategoryV1.fromDomain).toList();

    final backupProviders = providers.map((p) {
      final rec = recByProvider[p.id];
      return BackupProviderV1.fromDomain(p, recommendation: rec);
    }).toList();

    final payload = BharosaBackupPayloadV1(
      categories: backupCategories,
      providers: backupProviders,
    );

    return BharosaEnvelope(
      version: BharosaEnvelope.currentVersion,
      type: 'backup',
      payload: payload.toJson(),
      exportedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }
}
