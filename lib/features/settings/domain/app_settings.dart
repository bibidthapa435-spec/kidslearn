enum AppLanguage {
  nepali,
  english;

  AppLanguage get other =>
      this == AppLanguage.nepali ? AppLanguage.english : AppLanguage.nepali;
}

class AppSettings {
  const AppSettings({
    this.language = AppLanguage.nepali,
    this.soundOn = true,
    this.effectsOn = true,
    this.voiceOn = true,
    this.slowVoice = false,
    this.musicOn = true,
    this.masterVolume = 1,
    this.voiceVolume = 1,
    this.effectsVolume = 0.6,
    this.musicVolume = 0.6,
    this.dailyGoal = 3,
    this.breakMinutes = 0,
  });

  static const dailyGoals = [1, 3, 5, 10];

  /// Zero is off.
  static const breakChoices = [0, 15, 30, 45];

  final AppLanguage language;

  /// The main switch. Off silences everything.
  final bool soundOn;
  final bool effectsOn;
  final bool voiceOn;
  final bool slowVoice;
  final bool musicOn;

  /// Volumes run from 0 to 1. The main one turns all the others down with it.
  final double masterVolume;
  final double voiceVolume;
  final double effectsVolume;
  final double musicVolume;

  bool get canHearVoice => soundOn && voiceOn;

  /// Activities to finish in a day.
  final int dailyGoal;

  /// Minutes of play before the app suggests a rest.
  final int breakMinutes;

  AppSettings copyWith({
    AppLanguage? language,
    bool? soundOn,
    bool? effectsOn,
    bool? voiceOn,
    bool? slowVoice,
    bool? musicOn,
    double? masterVolume,
    double? voiceVolume,
    double? effectsVolume,
    double? musicVolume,
    int? dailyGoal,
    int? breakMinutes,
  }) => AppSettings(
    language: language ?? this.language,
    soundOn: soundOn ?? this.soundOn,
    effectsOn: effectsOn ?? this.effectsOn,
    voiceOn: voiceOn ?? this.voiceOn,
    slowVoice: slowVoice ?? this.slowVoice,
    musicOn: musicOn ?? this.musicOn,
    masterVolume: masterVolume ?? this.masterVolume,
    voiceVolume: voiceVolume ?? this.voiceVolume,
    effectsVolume: effectsVolume ?? this.effectsVolume,
    musicVolume: musicVolume ?? this.musicVolume,
    dailyGoal: dailyGoal ?? this.dailyGoal,
    breakMinutes: breakMinutes ?? this.breakMinutes,
  );
}

abstract interface class SettingsRepository {
  AppSettings load();
  Future<void> save(AppSettings settings);
}
