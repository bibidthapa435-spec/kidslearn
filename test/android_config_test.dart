import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _main = 'android/app/src/main';

String _read(String path) => File(path).readAsStringSync();

/// Guards settings that protect a child's data and are easy to lose by accident.
void main() {
  test('only language and sound settings can be backed up', () {
    final manifest = _read('$_main/AndroidManifest.xml');
    expect(manifest, contains('fullBackupContent="@xml/backup_rules"'));
    expect(
      manifest,
      contains('dataExtractionRules="@xml/data_extraction_rules"'),
    );
    for (final (file, rules) in [
      ('backup_rules', 1),
      ('data_extraction_rules', 2),
    ]) {
      final xml = _read('$_main/res/xml/$file.xml');
      expect(RegExp('<include').allMatches(xml), hasLength(rules));
      expect(
        RegExp(r'path="([^"]+)"').allMatches(xml).map((m) => m[1]).toSet(),
        {'datastore/FlutterSharedPreferences.preferences_pb'},
      );
    }
  });

  test('the app itself asks for no permissions', () {
    expect(
      _read('$_main/AndroidManifest.xml'),
      isNot(contains('uses-permission')),
    );
  });

  test('the icon has every part that Android asks for', () {
    final icon = _read('$_main/res/mipmap-anydpi-v26/ic_launcher.xml');
    for (final part in ['background', 'foreground', 'monochrome']) {
      expect(icon, contains('@mipmap/ic_launcher_$part'));
      final file = File('$_main/res/mipmap-xxxhdpi/ic_launcher_$part.png');
      expect(file.existsSync(), isTrue);
    }
  });
}
