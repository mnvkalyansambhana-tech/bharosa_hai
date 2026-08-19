class BharosaProviderPayloadV1 {
  final String id;
  final String name;
  final String categoryId;
  final String? categoryName;
  final String? primaryPhone;
  final String? secondaryPhone;
  final bool whatsapp;
  final String? notes;
  final String? priceNote;
  final String? locationText;
  final String? address;
  final String? tags;
  final String? recommendedByName;
  final String? recommenderType;

  const BharosaProviderPayloadV1({
    required this.id,
    required this.name,
    required this.categoryId,
    this.categoryName,
    this.primaryPhone,
    this.secondaryPhone,
    this.whatsapp = false,
    this.notes,
    this.priceNote,
    this.locationText,
    this.address,
    this.tags,
    this.recommendedByName,
    this.recommenderType,
  });

  factory BharosaProviderPayloadV1.fromJson(Map<String, dynamic> json) {
    return BharosaProviderPayloadV1(
      id: json['id'] as String,
      name: json['name'] as String,
      categoryId: json['categoryId'] as String,
      categoryName: json['categoryName'] as String?,
      primaryPhone: json['primaryPhone'] as String?,
      secondaryPhone: json['secondaryPhone'] as String?,
      whatsapp: json['whatsapp'] as bool? ?? false,
      notes: json['notes'] as String?,
      priceNote: json['priceNote'] as String?,
      locationText: json['locationText'] as String?,
      address: json['address'] as String?,
      tags: json['tags'] as String?,
      recommendedByName: json['recommendedByName'] as String?,
      recommenderType: json['recommenderType'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'categoryId': categoryId,
        if (categoryName != null) 'categoryName': categoryName,
        if (primaryPhone != null) 'primaryPhone': primaryPhone,
        if (secondaryPhone != null) 'secondaryPhone': secondaryPhone,
        'whatsapp': whatsapp,
        if (notes != null) 'notes': notes,
        if (priceNote != null) 'priceNote': priceNote,
        if (locationText != null) 'locationText': locationText,
        if (address != null) 'address': address,
        if (tags != null) 'tags': tags,
        if (recommendedByName != null) 'recommendedByName': recommendedByName,
        if (recommenderType != null) 'recommenderType': recommenderType,
      };
}

class BharosaListPayloadV1 {
  final String categoryId;
  final String? categoryName;
  final List<Map<String, dynamic>> providers;

  const BharosaListPayloadV1({
    required this.categoryId,
    this.categoryName,
    required this.providers,
  });

  factory BharosaListPayloadV1.fromJson(Map<String, dynamic> json) {
    return BharosaListPayloadV1(
      categoryId: json['categoryId'] as String,
      categoryName: json['categoryName'] as String?,
      providers: (json['providers'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'categoryId': categoryId,
        if (categoryName != null) 'categoryName': categoryName,
        'providers': providers,
      };
}

class BharosaEnvelope {
  static const int currentVersion = 1;

  final int version;
  final String type;
  final Map<String, dynamic> payload;
  final int exportedAt;

  const BharosaEnvelope({
    required this.version,
    required this.type,
    required this.payload,
    required this.exportedAt,
  });

  factory BharosaEnvelope.fromJson(Map<String, dynamic> json) {
    return BharosaEnvelope(
      version: json['version'] as int,
      type: json['type'] as String,
      payload: json['payload'] as Map<String, dynamic>,
      exportedAt: json['exportedAt'] as int,
    );
  }

  Map<String, dynamic> toJson() => {
        'version': version,
        'type': type,
        'payload': payload,
        'exportedAt': exportedAt,
      };
}
