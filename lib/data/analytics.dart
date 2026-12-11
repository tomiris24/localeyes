import 'package:flutter/foundation.dart';

/// What happened in the app, as one line in the debug console.
///
/// Deliberately thin: an event name and a couple of short labels, nothing
/// that identifies a person. There is no analytics SDK in this app and
/// nothing leaves the phone — the funnel is here to be read during a demo.
class Analytics {
  Analytics._();

  /// Turned off in tests that do not care about the console.
  static bool enabled = true;

  static void track(String name, [Map<String, String> props = const {}]) {
    if (!enabled) return;
    debugPrint('analytics: $name ${props.isEmpty ? '' : props}');
  }
}
