import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/tables.dart';

part 'provider_dao.g.dart';

@DriftAccessor(tables: [Providers, Recommendations])
class ProviderDao extends DatabaseAccessor<AppDatabase>
    with _$ProviderDaoMixin {
  ProviderDao(super.db);

  Stream<List<Provider>> watchByCategory(String categoryId) {
    return (select(providers)
          ..where((p) => p.categoryId.equals(categoryId))
          ..where((p) => p.deletedAt.isNull())
          ..orderBy([
            (p) => OrderingTerm.desc(p.favorite),
            (p) => OrderingTerm.asc(p.name),
          ]))
        .watch();
  }

  Future<Provider?> findById(String id) {
    return (select(providers)..where((p) => p.id.equals(id)))
        .getSingleOrNull();
  }

  Future<List<Provider>> findByPhone(String phone) {
    return (select(providers)
          ..where((p) => p.primaryPhone.equals(phone) |
              p.secondaryPhone.equals(phone))
          ..where((p) => p.deletedAt.isNull()))
        .get();
  }

  Future<void> upsert(ProvidersCompanion entry) =>
      into(providers).insertOnConflictUpdate(entry);

  Future<void> softDelete(String id) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return (update(providers)..where((p) => p.id.equals(id))).write(
      ProvidersCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  Future<void> incrementUsage(String id) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final row = await findById(id);
    if (row == null) return;
    await (update(providers)..where((p) => p.id.equals(id))).write(
      ProvidersCompanion(
        usageCount: Value(row.usageCount + 1),
        lastUsedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> upsertRecommendation(RecommendationsCompanion entry) =>
      into(recommendations).insertOnConflictUpdate(entry);

  Stream<List<Provider>> watchFavorites() {
    return (select(providers)
          ..where((p) => p.favorite.equals(true))
          ..where((p) => p.deletedAt.isNull())
          ..orderBy([(p) => OrderingTerm.asc(p.name)]))
        .watch();
  }

  Future<List<Provider>> search(String query) async {
    final pattern = '%$query%';
    final byFields = await (select(providers)
          ..where((p) =>
              p.name.like(pattern) |
              p.primaryPhone.like(pattern) |
              p.locationText.like(pattern) |
              p.notes.like(pattern) |
              p.tags.like(pattern))
          ..where((p) => p.deletedAt.isNull()))
        .get();

    // Also search recommender names
    final matchingRecs = await (select(recommendations)
          ..where((r) => r.recommenderName.like(pattern))
          ..where((r) => r.deletedAt.isNull()))
        .get();

    List<Provider> byRecommender = [];
    if (matchingRecs.isNotEmpty) {
      final ids = matchingRecs.map((r) => r.providerId).toSet().toList();
      byRecommender = await (select(providers)
            ..where((p) => p.id.isIn(ids))
            ..where((p) => p.deletedAt.isNull()))
          .get();
    }

    final seen = <String>{};
    final merged = <Provider>[];
    for (final p in [...byFields, ...byRecommender]) {
      if (seen.add(p.id)) merged.add(p);
    }
    merged.sort((a, b) => a.name.compareTo(b.name));
    return merged;
  }

  Future<Recommendation?> findRecommendationByProvider(String providerId) {
    return (select(recommendations)
          ..where((r) => r.providerId.equals(providerId))
          ..where((r) => r.deletedAt.isNull()))
        .getSingleOrNull();
  }

  Future<List<Provider>> getAllProviders() {
    return (select(providers)
          ..where((p) => p.deletedAt.isNull())
          ..orderBy([(p) => OrderingTerm.asc(p.name)]))
        .get();
  }

  Future<List<Recommendation>> getAllRecommendations() {
    return (select(recommendations)
          ..where((r) => r.deletedAt.isNull()))
        .get();
  }
}
