import 'package:uuid/uuid.dart';

enum RecommenderType { self, person, community, curator }

class ServiceProvider {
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
  final int? deletedAt;
  final int? localRevision;
  final String? ownerId;

  const ServiceProvider({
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
    this.deletedAt,
    this.localRevision,
    this.ownerId,
  });

  static String newId() => const Uuid().v4();

  ServiceProvider copyWith({
    String? name,
    String? categoryId,
    String? primaryPhone,
    String? secondaryPhone,
    bool? whatsapp,
    String? notes,
    String? privateNotes,
    String? priceNote,
    String? locationText,
    String? address,
    String? tags,
    bool? favorite,
    int? personalRating,
    int? usageCount,
    int? lastUsedAt,
    int? updatedAt,
    int? deletedAt,
    int? localRevision,
  }) {
    return ServiceProvider(
      id: id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      primaryPhone: primaryPhone ?? this.primaryPhone,
      secondaryPhone: secondaryPhone ?? this.secondaryPhone,
      whatsapp: whatsapp ?? this.whatsapp,
      notes: notes ?? this.notes,
      privateNotes: privateNotes ?? this.privateNotes,
      priceNote: priceNote ?? this.priceNote,
      locationText: locationText ?? this.locationText,
      address: address ?? this.address,
      tags: tags ?? this.tags,
      favorite: favorite ?? this.favorite,
      personalRating: personalRating ?? this.personalRating,
      usageCount: usageCount ?? this.usageCount,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      localRevision: localRevision ?? this.localRevision,
      ownerId: ownerId,
    );
  }
}

class Recommendation {
  final String id;
  final String providerId;
  final RecommenderType recommenderType;
  final String? recommenderName;
  final String? note;
  final String? fromUserId;
  final int createdAt;
  final int? deletedAt;

  const Recommendation({
    required this.id,
    required this.providerId,
    required this.recommenderType,
    this.recommenderName,
    this.note,
    this.fromUserId,
    required this.createdAt,
    this.deletedAt,
  });

  static String newId() => const Uuid().v4();
}
