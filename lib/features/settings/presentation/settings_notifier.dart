import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/save_safely.dart';
import '../domain/app_settings.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => throw UnimplementedError('Overridden at start-up'),
);

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).load();

  Future<void> setLanguage(AppLanguage language) =>
      _update(state.copyWith(language: language));

  Future<void> toggleSound() =>
      _update(state.copyWith(soundOn: !state.soundOn));

  Future<void> setSound({
    bool? soundOn,
    bool? effectsOn,
    bool? voiceOn,
    bool? slowVoice,
    bool? musicOn,
    double? masterVolume,
    double? voiceVolume,
    double? effectsVolume,
    double? musicVolume,
  }) => _update(
    state.copyWith(
      soundOn: soundOn,
      effectsOn: effectsOn,
      voiceOn: voiceOn,
      slowVoice: slowVoice,
      musicOn: musicOn,
      masterVolume: masterVolume,
      voiceVolume: voiceVolume,
      effectsVolume: effectsVolume,
      musicVolume: musicVolume,
    ),
  );

  Future<void> setDailyGoal(int goal) =>
      _update(state.copyWith(dailyGoal: goal));

  Future<void> setBreakMinutes(int minutes) =>
      _update(state.copyWith(breakMinutes: minutes));

  Future<void> _update(AppSettings next) {
    state = next;
    return saveSafely(() => ref.read(settingsRepositoryProvider).save(next));
  }
}
