import '../entities/category.dart';

abstract class CategoryRepository {
  Stream<List<Category>> watchAll();
  Future<List<Category>> getAll();
  Future<void> save(Category category);
  Future<void> reorder(List<String> orderedIds);
  Future<void> archive(String id);
  Future<void> delete(String id);
}
