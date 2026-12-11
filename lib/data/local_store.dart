import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Everything the app keeps on the phone itself, in one place.
///
/// The store is opened once, in `main()`, before the first frame — see
/// [init]. That matters for the theme: reading the saved appearance
/// asynchronously after `runApp` would paint one white frame before the dark
/// theme arrives, which is exactly the flicker this avoids.
///
/// It holds preferences and a cache, never a secret: `SharedPreferences` is a
/// plain plist on iOS and an XML file on Android, readable on a rooted or
/// jailbroken device. The session token is therefore **not** here — it lives
/// in the iOS Keychain / Android Keystore, behind [readToken] and
/// [writeToken]. A token written by an older build is moved there on the
/// first launch and deleted from the preferences file.
class LocalStore {
  LocalStore._();

  /// Dark mode: true, false, or absent, which means "follow the phone".
  static const String themeKey = 'app_theme_dark_mode';

  /// What the traveller wants to be called on this device.
  static const String nameKey = 'user_display_name';

  /// The notes list, as one JSON string.
  static const String notesKey = 'trip_notes';

  /// What is in the cart, as one JSON string.
  static const String cartKey = 'cart_items';

  /// Whether the three intro cards have been seen on this phone.
  static const String introKey = 'intro_seen';

  /// The photo diary, as one JSON string. Only the paths are here — the
  /// photographs themselves sit in the app's own folder.

  /// Where older builds kept the token. Only read now, to move it across.
  static const String legacyTokenKey = 'auth.token';

  static const String tokenKey = 'auth.token';
  static const String hasAccountKey = 'auth.hasAccount';

  static const String guestName = 'Guest User';

  static SharedPreferences? _prefs;

  /// The Keychain on iOS, the Keystore-backed EncryptedSharedPreferences on
  /// Android. Only the session token goes in here.
  static FlutterSecureStorage _secure = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  /// Swapped for an in-memory stand-in in tests, where there is no Keychain.
  static set secureStorage(FlutterSecureStorage storage) => _secure = storage;

  /// Opens the store. Called from `main()` before `runApp`, so every read
  /// below is synchronous afterwards and no screen needs a FutureBuilder.
  static Future<SharedPreferences> init() async =>
      _prefs ??= await SharedPreferences.getInstance();

  /// Throws if the store was not opened — a programming error, not something
  /// to handle at runtime.
  static SharedPreferences get prefs {
    final SharedPreferences? prefs = _prefs;
    if (prefs == null) {
      throw StateError('LocalStore.init() must run before runApp()');
    }
    return prefs;
  }

  /// Drops the cached instance. Tests call it between cases, together with
  /// `SharedPreferences.setMockInitialValues`.
  static void reset() => _prefs = null;

  // --- The session token --------------------------------------------------

  /// Reads the token out of the Keychain, moving across anything an older
  /// build left in the preferences file.
  static Future<String?> readToken() async {
    final String? legacy = prefs.getString(legacyTokenKey);
    if (legacy != null && legacy.isNotEmpty) {
      await _secure.write(key: tokenKey, value: legacy);
      await prefs.remove(legacyTokenKey);
      return legacy;
    }
    return _secure.read(key: tokenKey);
  }

  static Future<void> writeToken(String token) =>
      _secure.write(key: tokenKey, value: token);

  static Future<void> clearToken() => _secure.delete(key: tokenKey);

  // --- Appearance ---------------------------------------------------------

  /// Null when nothing was chosen: the app then follows the phone.
  static bool? get darkMode => prefs.getBool(themeKey);

  static Future<void> setDarkMode(bool value) => prefs.setBool(themeKey, value);

  static Future<void> clearDarkMode() => prefs.remove(themeKey);

  // --- Display name -------------------------------------------------------

  static String get displayName => prefs.getString(nameKey) ?? guestName;

  static bool get hasDisplayName =>
      (prefs.getString(nameKey) ?? '').trim().isNotEmpty;

  static Future<void> setDisplayName(String value) =>
      prefs.setString(nameKey, value.trim());

  // --- Intro --------------------------------------------------------------

  static bool get introSeen => prefs.getBool(introKey) ?? false;

  static Future<void> setIntroSeen() => prefs.setBool(introKey, true);

  // --- Cart ---------------------------------------------------------------

  static String? get cartJson => prefs.getString(cartKey);

  static Future<void> setCartJson(String value) =>
      prefs.setString(cartKey, value);

  // --- Notes --------------------------------------------------------------

  static String? get notesJson => prefs.getString(notesKey);

  static Future<void> setNotesJson(String value) =>
      prefs.setString(notesKey, value);

  /// Everything this phone keeps about the person using it. Called when an
  /// account is deleted: "we delete your data" has to include the copy on
  /// the device, not only the rows on the server.
  static Future<void> clearPersonalData() async {
    await prefs.remove(notesKey);
    await prefs.remove(nameKey);
    await prefs.remove(cartKey);
  }
}
