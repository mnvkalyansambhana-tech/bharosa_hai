// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_dao.dart';

// ignore_for_file: type=lint
mixin _$ProviderDaoMixin on DatabaseAccessor<AppDatabase> {
  $CategoriesTable get categories => attachedDatabase.categories;
  $ProvidersTable get providers => attachedDatabase.providers;
  $RecommendationsTable get recommendations => attachedDatabase.recommendations;
  ProviderDaoManager get managers => ProviderDaoManager(this);
}

class ProviderDaoManager {
  final _$ProviderDaoMixin _db;
  ProviderDaoManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db.attachedDatabase, _db.categories);
  $$ProvidersTableTableManager get providers =>
      $$ProvidersTableTableManager(_db.attachedDatabase, _db.providers);
  $$RecommendationsTableTableManager get recommendations =>
      $$RecommendationsTableTableManager(
        _db.attachedDatabase,
        _db.recommendations,
      );
}
