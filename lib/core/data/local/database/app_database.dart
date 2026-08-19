import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../tables/tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Categories,
  Providers,
  Recommendations,
  AppPreferencesTable,
  ShareSettingsTable,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedData();
        },
      );

  Future<void> deleteAllUserData() async {
    await transaction(() async {
      await delete(recommendations).go();
      await delete(providers).go();
      await (delete(categories)
            ..where((c) => c.isPredefined.equals(false)))
          .go();
      await (update(categories)
            ..where((c) => c.isPredefined.equals(true)))
          .write(CategoriesCompanion(
        archived: const Value(false),
        deletedAt: const Value(null),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ));
    });
  }

  Future<void> _seedData() async {
    final now = DateTime.now().millisecondsSinceEpoch;

    // Seed app_preferences singleton row
    await into(appPreferencesTable).insert(
      AppPreferencesTableCompanion.insert(id: Value(0)),
      mode: InsertMode.insertOrIgnore,
    );

    // Seed share_settings singleton row
    await into(shareSettingsTable).insert(
      ShareSettingsTableCompanion.insert(id: Value(0)),
      mode: InsertMode.insertOrIgnore,
    );

    // Seed 15 predefined categories
    const predefined = [
      ('plumbing', 'Plumbing', '🔧'),
      ('electrical', 'Electrical', '⚡'),
      ('carpentry', 'Carpentry', '🪚'),
      ('painting', 'Painting', '🎨'),
      ('ac_repair', 'AC & Appliances', '❄️'),
      ('cleaning', 'Cleaning', '🧹'),
      ('pest_control', 'Pest Control', '🐛'),
      ('masonry', 'Masonry', '🧱'),
      ('movers', 'Movers & Packers', '📦'),
      ('driver', 'Driver', '🚗'),
      ('cook', 'Cook / Catering', '🍳'),
      ('security', 'Security', '🔒'),
      ('gardening', 'Gardening', '🌿'),
      ('internet', 'Internet / Cable', '📡'),
      ('other', 'Other', '🛠️'),
    ];

    for (var i = 0; i < predefined.length; i++) {
      final (id, name, icon) = predefined[i];
      await into(categories).insert(
        CategoriesCompanion.insert(
          id: id,
          name: name,
          icon: Value(icon),
          sortOrder: i,
          isPredefined: const Value(true),
          createdAt: now,
          updatedAt: now,
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'bharosa_hai.db'));
    return NativeDatabase.createInBackground(file);
  });
}
