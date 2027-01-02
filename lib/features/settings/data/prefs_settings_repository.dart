import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_settings.dart';

class PrefsSettingsRepository implements SettingsRepository {
  PrefsSettingsRepository(this._prefs);

  static const _language = 'language';
  static const _soundOn = 'soundOn';
  static const _effectsOn = 'effectsOn';
  static const _voiceOn = 'voiceOn';
  static const _slowVoice = 'slowVoice';
  static const _musicOn = 'musicOn';
  static const _masterVolume = 'masterVolume';
  static const _voiceVolume = 'voiceVolume';
  static const _effectsVolume = 'effectsVolume';
  static const _musicVolume = 'musicVolume';
  static const _dailyGoal = 'dailyGoal';
  static const _breakMinutes = 'breakMinutes';

  final SharedPreferencesWithCache _prefs;

  static Future<PrefsSettingsRepository> open() async =>
      PrefsSettingsRepository(
        await SharedPreferencesWithCache.create(
          cacheOptions: const SharedPreferencesWithCacheOptions(
            allowList: {
              _language,
              _soundOn,
              _effectsOn,
              _voiceOn,
              _slowVoice,
              _musicOn,
              _masterVolume,
              _voiceVolume,
              _effectsVolume,
              _musicVolume,
              _dailyGoal,
              _breakMinutes,
            },
          ),
        ),
      );

  @override
  AppSettings load() => AppSettings(
    language:
        AppLanguage.values.asNameMap()[_prefs.getString(_language)] ??
        AppLanguage.nepali,
    soundOn: _prefs.getBool(_soundOn) ?? true,
    effectsOn: _prefs.getBool(_effectsOn) ?? true,
    voiceOn: _prefs.getBool(_voiceOn) ?? true,
    slowVoice: _prefs.getBool(_slowVoice) ?? false,
    musicOn: _prefs.getBool(_musicOn) ?? true,
    masterVolume: _volume(_masterVolume, 1),
    voiceVolume: _volume(_voiceVolume, 1),
    effectsVolume: _volume(_effectsVolume, 0.6),
    musicVolume: _volume(_musicVolume, 0.6),
    dailyGoal: _oneOf(AppSettings.dailyGoals, _prefs.getInt(_dailyGoal), 3),
    breakMinutes: _oneOf(
      AppSettings.breakChoices,
      _prefs.getInt(_breakMinutes),
      0,
    ),
  );

  double _volume(String key, double fallback) {
    final saved = _prefs.getDouble(key);
    return saved != null && saved >= 0 && saved <= 1 ? saved : fallback;
  }

  static int _oneOf(List<int> allowed, int? saved, int fallback) =>
      allowed.contains(saved) ? saved! : fallback;

  @override
  Future<void> save(AppSettings settings) async {
    await _prefs.setString(_language, settings.language.name);
    await _prefs.setBool(_soundOn, settings.soundOn);
    await _prefs.setBool(_effectsOn, settings.effectsOn);
    await _prefs.setBool(_voiceOn, settings.voiceOn);
    await _prefs.setBool(_slowVoice, settings.slowVoice);
    await _prefs.setBool(_musicOn, settings.musicOn);
    await _prefs.setDouble(_masterVolume, settings.masterVolume);
    await _prefs.setDouble(_voiceVolume, settings.voiceVolume);
    await _prefs.setDouble(_effectsVolume, settings.effectsVolume);
    await _prefs.setDouble(_musicVolume, settings.musicVolume);
    await _prefs.setInt(_dailyGoal, settings.dailyGoal);
    await _prefs.setInt(_breakMinutes, settings.breakMinutes);
  }
}
