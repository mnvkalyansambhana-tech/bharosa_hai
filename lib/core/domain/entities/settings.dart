enum AppTheme { system, light, dark }

class AppPreferences {
  final AppTheme theme;
  const AppPreferences({this.theme = AppTheme.system});
  AppPreferences copyWith({AppTheme? theme}) =>
      AppPreferences(theme: theme ?? this.theme);
}

class ShareSettings {
  final bool includePhone;
  final bool includeNotes;
  final bool includePrice;
  final bool includeLocation;
  final bool includeRecommender;

  const ShareSettings({
    this.includePhone = true,
    this.includeNotes = false,
    this.includePrice = true,
    this.includeLocation = true,
    this.includeRecommender = true,
  });

  ShareSettings copyWith({
    bool? includePhone,
    bool? includeNotes,
    bool? includePrice,
    bool? includeLocation,
    bool? includeRecommender,
  }) {
    return ShareSettings(
      includePhone: includePhone ?? this.includePhone,
      includeNotes: includeNotes ?? this.includeNotes,
      includePrice: includePrice ?? this.includePrice,
      includeLocation: includeLocation ?? this.includeLocation,
      includeRecommender: includeRecommender ?? this.includeRecommender,
    );
  }
}
