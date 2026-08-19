import '../../../domain/entities/category.dart';
import '../../../domain/repositories/category_repository.dart';
import '../daos/category_dao.dart';
import '../mappers/category_mapper.dart';

class LocalCategoryRepository implements CategoryRepository {
  final CategoryDao _dao;
  LocalCategoryRepository(this._dao);

  @override
  Stream<List<Category>> watchAll() =>
      _dao.watchAllActive().map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<List<Category>> getAll() async {
    final rows = await _dao.getAll();
    return rows.map((r) => r.toDomain()).toList();
  }

  @override
  Future<void> save(Category category) =>
      _dao.upsert(category.toCompanion());

  @override
  Future<void> reorder(List<String> orderedIds) =>
      _dao.updateSortOrders(orderedIds);

  @override
  Future<void> archive(String id) => _dao.setArchived(id, archived: true);

  @override
  Future<void> delete(String id) => _dao.softDelete(id);
}
