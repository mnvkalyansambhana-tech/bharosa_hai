import '../../../domain/entities/provider.dart';
import '../../../domain/repositories/provider_repository.dart';
import '../daos/provider_dao.dart';
import '../mappers/provider_mapper.dart';

class LocalProviderRepository implements ServiceProviderRepository {
  final ProviderDao _dao;
  LocalProviderRepository(this._dao);

  @override
  Stream<List<ServiceProvider>> watchByCategory(String categoryId) => _dao
      .watchByCategory(categoryId)
      .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<ServiceProvider?> findById(String id) async {
    final row = await _dao.findById(id);
    return row?.toDomain();
  }

  @override
  Future<List<ServiceProvider>> search(String query) async {
    if (query.isEmpty) return [];
    final rows = await _dao.search(query);
    return rows.map((r) => r.toDomain()).toList();
  }

  @override
  Future<void> save(ServiceProvider provider) =>
      _dao.upsert(provider.toCompanion());

  @override
  Future<void> saveRecommendation(Recommendation recommendation) =>
      _dao.upsertRecommendation(recommendation.toCompanion());

  @override
  Future<Recommendation?> findRecommendationByProvider(
      String providerId) async {
    final row = await _dao.findRecommendationByProvider(providerId);
    return row?.toDomain();
  }

  @override
  Future<void> delete(String id) => _dao.softDelete(id);

  @override
  Future<List<ServiceProvider>> findByPhone(String normalizedPhone) async {
    final rows = await _dao.findByPhone(normalizedPhone);
    return rows.map((r) => r.toDomain()).toList();
  }

  @override
  Future<void> incrementUsage(String id) => _dao.incrementUsage(id);

  @override
  Stream<List<ServiceProvider>> watchFavorites() => _dao
      .watchFavorites()
      .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<List<ServiceProvider>> getAll() async {
    final rows = await _dao.getAllProviders();
    return rows.map((r) => r.toDomain()).toList();
  }

  @override
  Future<List<Recommendation>> getAllRecommendations() async {
    final rows = await _dao.getAllRecommendations();
    return rows.map((r) => r.toDomain()).toList();
  }
}
