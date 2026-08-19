import 'package:uuid/uuid.dart';

class Category {
  final String id;
  final String name;
  final String? icon;
  final int sortOrder;
  final bool isPredefined;
  final bool archived;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;

  const Category({
    required this.id,
    required this.name,
    this.icon,
    required this.sortOrder,
    required this.isPredefined,
    this.archived = false,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  static String newId() => const Uuid().v4();

  Category copyWith({
    String? name,
    String? icon,
    int? sortOrder,
    bool? archived,
    int? updatedAt,
    int? deletedAt,
  }) {
    return Category(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      sortOrder: sortOrder ?? this.sortOrder,
      isPredefined: isPredefined,
      archived: archived ?? this.archived,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
