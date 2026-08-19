import 'package:drift/drift.dart';

import '../../../domain/entities/category.dart' as domain;
import '../database/app_database.dart';
import '../tables/tables.dart';

extension CategoryRowMapper on Category {
  domain.Category toDomain() => domain.Category(
        id: id,
        name: name,
        icon: icon,
        sortOrder: sortOrder,
        isPredefined: isPredefined,
        archived: archived,
        createdAt: createdAt,
        updatedAt: updatedAt,
        deletedAt: deletedAt,
      );
}

extension DomainCategoryMapper on domain.Category {
  CategoriesCompanion toCompanion() => CategoriesCompanion(
        id: Value(id),
        name: Value(name),
        icon: Value(icon),
        sortOrder: Value(sortOrder),
        isPredefined: Value(isPredefined),
        archived: Value(archived),
        createdAt: Value(createdAt),
        updatedAt: Value(updatedAt),
        deletedAt: Value(deletedAt),
      );
}
