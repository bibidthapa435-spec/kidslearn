import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_settings.dart';

class PrefsSettingsRepository implements SettingsRepository {
  PrefsSettingsRepository(this._prefs);

  static const _language = 'language';
  static const _soundOn = 'soundOn';

  final SharedPreferencesWithCache _prefs;

  static Future<PrefsSettingsRepository> open() async =>
      PrefsSettingsRepository(
        await SharedPreferencesWithCache.create(
          cacheOptions: const SharedPreferencesWithCacheOptions(
            allowList: {_language, _soundOn},
          ),
        ),
      );

  @override
  AppSettings load() => AppSettings(
    language:
        AppLanguage.values.asNameMap()[_prefs.getString(_language)] ??
        AppLanguage.nepali,
    soundOn: _prefs.getBool(_soundOn) ?? true,
  );

  @override
  Future<void> save(AppSettings settings) async {
    await _prefs.setString(_language, settings.language.name);
    await _prefs.setBool(_soundOn, settings.soundOn);
  }
}
