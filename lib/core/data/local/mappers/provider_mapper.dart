import 'package:drift/drift.dart';

import '../../../domain/entities/provider.dart' as domain;
import '../database/app_database.dart';
import '../tables/tables.dart';

extension ProviderRowMapper on Provider {
  domain.ServiceProvider toDomain() => domain.ServiceProvider(
        id: id,
        name: name,
        categoryId: categoryId,
        primaryPhone: primaryPhone,
        secondaryPhone: secondaryPhone,
        whatsapp: whatsapp,
        notes: notes,
        privateNotes: privateNotes,
        priceNote: priceNote,
        locationText: locationText,
        address: address,
        tags: tags,
        favorite: favorite,
        personalRating: personalRating,
        usageCount: usageCount,
        lastUsedAt: lastUsedAt,
        createdAt: createdAt,
        updatedAt: updatedAt,
        deletedAt: deletedAt,
        localRevision: localRevision,
        ownerId: ownerId,
      );
}

extension DomainProviderMapper on domain.ServiceProvider {
  ProvidersCompanion toCompanion() => ProvidersCompanion(
        id: Value(id),
        name: Value(name),
        categoryId: Value(categoryId),
        primaryPhone: Value(primaryPhone),
        secondaryPhone: Value(secondaryPhone),
        whatsapp: Value(whatsapp),
        notes: Value(notes),
        privateNotes: Value(privateNotes),
        priceNote: Value(priceNote),
        locationText: Value(locationText),
        address: Value(address),
        tags: Value(tags),
        favorite: Value(favorite),
        personalRating: Value(personalRating),
        usageCount: Value(usageCount),
        lastUsedAt: Value(lastUsedAt),
        createdAt: Value(createdAt),
        updatedAt: Value(updatedAt),
        deletedAt: Value(deletedAt),
        localRevision: Value(localRevision),
        ownerId: Value(ownerId),
      );
}

extension RecommendationRowMapper on Recommendation {
  domain.Recommendation toDomain() => domain.Recommendation(
        id: id,
        providerId: providerId,
        recommenderType:
            domain.RecommenderType.values.byName(recommenderType),
        recommenderName: recommenderName,
        note: note,
        fromUserId: fromUserId,
        createdAt: createdAt,
        deletedAt: deletedAt,
      );
}

extension DomainRecommendationMapper on domain.Recommendation {
  RecommendationsCompanion toCompanion() => RecommendationsCompanion(
        id: Value(id),
        providerId: Value(providerId),
        recommenderType: Value(recommenderType.name),
        recommenderName: Value(recommenderName),
        note: Value(note),
        fromUserId: Value(fromUserId),
        createdAt: Value(createdAt),
        deletedAt: Value(deletedAt),
      );
}
