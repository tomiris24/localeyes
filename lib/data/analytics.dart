import 'api_client.dart';
import 'localeyes_api.dart';

/// What happened in the app, reported to our own server.
///
/// Deliberately thin: an event name and a couple of short labels. No message
/// text, no email, nothing that identifies a person on its own — the account
/// id the server attaches is enough to count people, and it is deleted with
/// the account. There is no third-party analytics SDK in this app.
///
/// Reporting never blocks a screen and never shows an error: a funnel is not
/// worth interrupting somebody's booking for.
class Analytics {
  Analytics._();

  static LocalEyesApi api = LocalEyesApi();

  /// Turned off in tests that do not care, so a missing server cannot slow a
  /// case down.
  static bool enabled = true;

  static void track(String name, [Map<String, String> props = const {}]) {
    if (!enabled) return;
    api.trackEvent(name, props).catchError((Object error) {
      if (error is! ApiException) throw error;
    });
  }
}
