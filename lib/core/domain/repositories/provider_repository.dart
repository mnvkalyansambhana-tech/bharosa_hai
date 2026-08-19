import '../entities/provider.dart';

abstract class ServiceProviderRepository {
  Stream<List<ServiceProvider>> watchByCategory(String categoryId);
  Future<ServiceProvider?> findById(String id);
  Future<List<ServiceProvider>> search(String query);
  Future<List<ServiceProvider>> getAll();
  Future<List<Recommendation>> getAllRecommendations();
  Future<void> save(ServiceProvider provider);
  Future<void> saveRecommendation(Recommendation recommendation);
  Future<Recommendation?> findRecommendationByProvider(String providerId);
  Future<void> delete(String id);
  Future<List<ServiceProvider>> findByPhone(String normalizedPhone);
  Future<void> incrementUsage(String id);
  Stream<List<ServiceProvider>> watchFavorites();
}
