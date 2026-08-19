import 'package:drift/drift.dart';

class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get icon => text().nullable()();
  IntColumn get sortOrder => integer()();
  BoolColumn get isPredefined => boolean().withDefault(const Constant(false))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Providers extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get categoryId => text().references(Categories, #id)();
  TextColumn get primaryPhone => text().nullable()();
  TextColumn get secondaryPhone => text().nullable()();
  BoolColumn get whatsapp => boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();
  TextColumn get privateNotes => text().nullable()();
  TextColumn get priceNote => text().nullable()();
  TextColumn get locationText => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get tags => text().nullable()();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  IntColumn get personalRating => integer().nullable()();
  IntColumn get usageCount => integer().withDefault(const Constant(0))();
  IntColumn get lastUsedAt => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  IntColumn get localRevision => integer().nullable()();
  TextColumn get ownerId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Recommendations extends Table {
  TextColumn get id => text()();
  TextColumn get providerId =>
      text().unique().references(Providers, #id)();
  TextColumn get recommenderType => text()();
  TextColumn get recommenderName => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get fromUserId => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class AppPreferencesTable extends Table {
  @override
  String get tableName => 'app_preferences';

  IntColumn get id =>
      integer().withDefault(const Constant(0))();
  TextColumn get theme =>
      text().withDefault(const Constant('system'))();

  @override
  Set<Column> get primaryKey => {id};
}

class ShareSettingsTable extends Table {
  @override
  String get tableName => 'share_settings';

  IntColumn get id =>
      integer().withDefault(const Constant(0))();
  BoolColumn get includePhone =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get includeNotes =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get includePrice =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get includeLocation =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get includeRecommender =>
      boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}
