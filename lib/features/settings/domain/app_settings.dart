enum AppLanguage {
  nepali,
  english;

  AppLanguage get other =>
      this == AppLanguage.nepali ? AppLanguage.english : AppLanguage.nepali;
}

class AppSettings {
  const AppSettings({this.language = AppLanguage.nepali, this.soundOn = true});

  final AppLanguage language;
  final bool soundOn;

  AppSettings copyWith({AppLanguage? language, bool? soundOn}) => AppSettings(
    language: language ?? this.language,
    soundOn: soundOn ?? this.soundOn,
  );
}

abstract interface class SettingsRepository {
  AppSettings load();
  Future<void> save(AppSettings settings);
}
