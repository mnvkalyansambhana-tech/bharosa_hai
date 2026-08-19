import '../../../domain/entities/category.dart';
import '../../../domain/entities/provider.dart';

class BackupCategoryV1 {
  final String id;
  final String name;
  final String? icon;
  final int sortOrder;
  final bool isPredefined;
  final bool archived;
  final int createdAt;
  final int updatedAt;

  const BackupCategoryV1({
    required this.id,
    required this.name,
    this.icon,
    required this.sortOrder,
    required this.isPredefined,
    required this.archived,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BackupCategoryV1.fromDomain(Category c) => BackupCategoryV1(
        id: c.id,
        name: c.name,
        icon: c.icon,
        sortOrder: c.sortOrder,
        isPredefined: c.isPredefined,
        archived: c.archived,
        createdAt: c.createdAt,
        updatedAt: c.updatedAt,
      );

  factory BackupCategoryV1.fromJson(Map<String, dynamic> j) => BackupCategoryV1(
        id: j['id'] as String,
        name: j['name'] as String,
        icon: j['icon'] as String?,
        sortOrder: j['sortOrder'] as int,
        isPredefined: j['isPredefined'] as bool? ?? false,
        archived: j['archived'] as bool? ?? false,
        createdAt: j['createdAt'] as int,
        updatedAt: j['updatedAt'] as int,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (icon != null) 'icon': icon,
        'sortOrder': sortOrder,
        'isPredefined': isPredefined,
        'archived': archived,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };
}

class BackupRecommendationV1 {
  final String id;
  final String recommenderType;
  final String? recommenderName;
  final String? note;
  final int createdAt;

  const BackupRecommendationV1({
    required this.id,
    required this.recommenderType,
    this.recommenderName,
    this.note,
    required this.createdAt,
  });

  factory BackupRecommendationV1.fromDomain(Recommendation r) =>
      BackupRecommendationV1(
        id: r.id,
        recommenderType: r.recommenderType.name,
        recommenderName: r.recommenderName,
        note: r.note,
        createdAt: r.createdAt,
      );

  factory BackupRecommendationV1.fromJson(Map<String, dynamic> j) =>
      BackupRecommendationV1(
        id: j['id'] as String,
        recommenderType: j['recommenderType'] as String,
        recommenderName: j['recommenderName'] as String?,
        note: j['note'] as String?,
        createdAt: j['createdAt'] as int,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'recommenderType': recommenderType,
        if (recommenderName != null) 'recommenderName': recommenderName,
        if (note != null) 'note': note,
        'createdAt': createdAt,
      };
}

class BackupProviderV1 {
  final String id;
  final String name;
  final String categoryId;
  final String? primaryPhone;
  final String? secondaryPhone;
  final bool whatsapp;
  final String? notes;
  final String? privateNotes;
  final String? priceNote;
  final String? locationText;
  final String? address;
  final String? tags;
  final bool favorite;
  final int? personalRating;
  final int usageCount;
  final int? lastUsedAt;
  final int createdAt;
  final int updatedAt;
  final BackupRecommendationV1? recommendation;

  const BackupProviderV1({
    required this.id,
    required this.name,
    required this.categoryId,
    this.primaryPhone,
    this.secondaryPhone,
    this.whatsapp = false,
    this.notes,
    this.privateNotes,
    this.priceNote,
    this.locationText,
    this.address,
    this.tags,
    this.favorite = false,
    this.personalRating,
    this.usageCount = 0,
    this.lastUsedAt,
    required this.createdAt,
    required this.updatedAt,
    this.recommendation,
  });

  factory BackupProviderV1.fromDomain(
    ServiceProvider p, {
    Recommendation? recommendation,
  }) =>
      BackupProviderV1(
        id: p.id,
        name: p.name,
        categoryId: p.categoryId,
        primaryPhone: p.primaryPhone,
        secondaryPhone: p.secondaryPhone,
        whatsapp: p.whatsapp,
        notes: p.notes,
        privateNotes: p.privateNotes,
        priceNote: p.priceNote,
        locationText: p.locationText,
        address: p.address,
        tags: p.tags,
        favorite: p.favorite,
        personalRating: p.personalRating,
        usageCount: p.usageCount,
        lastUsedAt: p.lastUsedAt,
        createdAt: p.createdAt,
        updatedAt: p.updatedAt,
        recommendation: recommendation != null
            ? BackupRecommendationV1.fromDomain(recommendation)
            : null,
      );

  factory BackupProviderV1.fromJson(Map<String, dynamic> j) => BackupProviderV1(
        id: j['id'] as String,
        name: j['name'] as String,
        categoryId: j['categoryId'] as String,
        primaryPhone: j['primaryPhone'] as String?,
        secondaryPhone: j['secondaryPhone'] as String?,
        whatsapp: j['whatsapp'] as bool? ?? false,
        notes: j['notes'] as String?,
        privateNotes: j['privateNotes'] as String?,
        priceNote: j['priceNote'] as String?,
        locationText: j['locationText'] as String?,
        address: j['address'] as String?,
        tags: j['tags'] as String?,
        favorite: j['favorite'] as bool? ?? false,
        personalRating: j['personalRating'] as int?,
        usageCount: j['usageCount'] as int? ?? 0,
        lastUsedAt: j['lastUsedAt'] as int?,
        createdAt: j['createdAt'] as int,
        updatedAt: j['updatedAt'] as int,
        recommendation: j['recommendation'] != null
            ? BackupRecommendationV1.fromJson(
                j['recommendation'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'categoryId': categoryId,
        if (primaryPhone != null) 'primaryPhone': primaryPhone,
        if (secondaryPhone != null) 'secondaryPhone': secondaryPhone,
        'whatsapp': whatsapp,
        if (notes != null) 'notes': notes,
        if (privateNotes != null) 'privateNotes': privateNotes,
        if (priceNote != null) 'priceNote': priceNote,
        if (locationText != null) 'locationText': locationText,
        if (address != null) 'address': address,
        if (tags != null) 'tags': tags,
        'favorite': favorite,
        if (personalRating != null) 'personalRating': personalRating,
        'usageCount': usageCount,
        if (lastUsedAt != null) 'lastUsedAt': lastUsedAt,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        if (recommendation != null) 'recommendation': recommendation!.toJson(),
      };
}

class BharosaBackupPayloadV1 {
  final List<BackupCategoryV1> categories;
  final List<BackupProviderV1> providers;

  const BharosaBackupPayloadV1({
    required this.categories,
    required this.providers,
  });

  int get providerCount => providers.length;
  int get customCategoryCount =>
      categories.where((c) => !c.isPredefined).length;

  factory BharosaBackupPayloadV1.fromJson(Map<String, dynamic> j) =>
      BharosaBackupPayloadV1(
        categories: (j['categories'] as List)
            .map((e) =>
                BackupCategoryV1.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        providers: (j['providers'] as List)
            .map((e) =>
                BackupProviderV1.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'exportedProviderCount': providerCount,
        'exportedCategoryCount': categories.length,
        'categories': categories.map((c) => c.toJson()).toList(),
        'providers': providers.map((p) => p.toJson()).toList(),
      };
}
