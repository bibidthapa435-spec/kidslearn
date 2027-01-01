import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/presentation/settings_notifier.dart';
import 'strings.dart';

final stringsProvider = Provider<Strings>(
  (ref) => Strings(ref.watch(settingsProvider.select((s) => s.language))),
);
