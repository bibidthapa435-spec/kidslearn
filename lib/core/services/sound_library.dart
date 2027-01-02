import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Knows which sound files the app was built with. One that is missing is
/// named once in the log and then skipped, so it can never disturb a child.
class SoundLibrary {
  SoundLibrary([this._list = _bundled]);

  /// Animals and words recorded by people, which are added as files only.
  static String animal(String name) => 'animals/$name';
  static String narration(String language, String clip) =>
      'narration/${language}_$clip';

  static const _endings = ['wav', 'mp3', 'ogg', 'm4a'];

  static Future<List<String>> _bundled() async =>
      (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets();

  final Future<Iterable<String>> Function() _list;
  final _reported = <String>{};
  Set<String>? _files;

  /// The file for [name], such as `ui/tap`, as the audio player wants it: under
  /// `assets/`. Null when the app has none.
  Future<String?> find(String name, {bool optional = false}) async {
    final files = _files ??= (await _list()).toSet();
    for (final ending in _endings) {
      if (files.contains('assets/audio/$name.$ending')) {
        return 'audio/$name.$ending';
      }
    }
    if (!optional && _reported.add(name)) {
      debugPrint('Missing sound: assets/audio/$name.wav (see docs/SOUNDS.md)');
    }
    return null;
  }
}
