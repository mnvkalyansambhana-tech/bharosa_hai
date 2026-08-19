import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/tables.dart';

part 'category_dao.g.dart';

@DriftAccessor(tables: [Categories])
class CategoryDao extends DatabaseAccessor<AppDatabase>
    with _$CategoryDaoMixin {
  CategoryDao(super.db);

  Stream<List<Category>> watchAllActive() {
    return (select(categories)
          ..where((c) => c.deletedAt.isNull())
          ..where((c) => c.archived.equals(false))
          ..orderBy([(c) => OrderingTerm.asc(c.sortOrder)]))
        .watch();
  }

  Future<void> upsert(CategoriesCompanion entry) =>
      into(categories).insertOnConflictUpdate(entry);

  Future<void> softDelete(String id) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return (update(categories)..where((c) => c.id.equals(id))).write(
      CategoriesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  Future<void> setArchived(String id, {required bool archived}) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return (update(categories)..where((c) => c.id.equals(id))).write(
      CategoriesCompanion(
        archived: Value(archived),
        updatedAt: Value(now),
      ),
    );
  }

  Future<List<Category>> getAll() {
    return (select(categories)
          ..where((c) => c.deletedAt.isNull())
          ..orderBy([(c) => OrderingTerm.asc(c.sortOrder)]))
        .get();
  }

  Future<void> updateSortOrders(List<String> orderedIds) {
    return transaction(() async {
      final now = DateTime.now().millisecondsSinceEpoch;
      for (var i = 0; i < orderedIds.length; i++) {
        await (update(categories)..where((c) => c.id.equals(orderedIds[i])))
            .write(CategoriesCompanion(
          sortOrder: Value(i),
          updatedAt: Value(now),
        ));
      }
    });
  }
}
