import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'audio_service.dart';

final soundNavigatorObserverProvider = Provider<NavigatorObserver>(
  (ref) => SoundNavigatorObserver(ref.watch(audioServiceProvider)),
);

/// Gives a sound to every screen that opens or closes, however it happened: a
/// button, the phone's Back gesture or the arrow in the parent area. A button
/// with a sound of its own is heard instead.
class SoundNavigatorObserver extends NavigatorObserver {
  SoundNavigatorObserver(this._audio);

  final AudioService _audio;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    // The first screen was there before anyone touched anything.
    if (route is PageRoute && previousRoute != null) _audio.screenOpened();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute) _audio.screenClosed();
  }
}
