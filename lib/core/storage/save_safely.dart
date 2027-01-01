import 'package:flutter/foundation.dart';

/// Runs a storage write. A full or failing disk must never interrupt a child,
/// so the error is logged and the app carries on with the value in memory.
Future<void> saveSafely(Future<void> Function() write) async {
  try {
    await write();
  } catch (error) {
    debugPrint('Could not save: $error');
  }
}
