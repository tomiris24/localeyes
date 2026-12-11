import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:localeyes/data/local_store.dart';
import 'package:localeyes/data/mock_backend.dart';
import 'package:localeyes/models/account.dart';
import 'package:localeyes/models/catalog_item.dart';
import 'package:localeyes/models/local_person.dart';
import 'package:localeyes/models/spot.dart';
import 'package:localeyes/models/taxonomy.dart';
import 'package:localeyes/models/tour.dart';
import 'package:localeyes/providers/auth_controller.dart';
import 'package:localeyes/providers/data_store.dart';
import 'package:localeyes/providers/notes_controller.dart';
import 'package:localeyes/providers/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The demo data the app ships with (`assets/mock/`), read straight off disk.
///
/// Tests use the same files the app does, so a field that changes in the seed
/// changes in the tests too.
class SeedData {
  SeedData._();

  static const String password = 'secret123';
  static const String email = 'tomiris@narxoz.kz';

  static List<Object?> _list(String name) =>
      jsonDecode(File('assets/mock/$name.json').readAsStringSync())
          as List<Object?>;

  static Map<String, dynamic> _object(String name) =>
      jsonDecode(File('assets/mock/$name.json').readAsStringSync())
          as Map<String, dynamic>;

  static List<Tour> get tours =>
      _list('tours').cast<Map<String, dynamic>>().map(Tour.fromJson).toList();

  static List<LocalPerson> get people => _list(
    'locals',
  ).cast<Map<String, dynamic>>().map(LocalPerson.fromJson).toList();

  static List<Spot> get spots =>
      _list('spots').cast<Map<String, dynamic>>().map(Spot.fromJson).toList();

  static List<CatalogItem> get catalog => _list(
    'catalog',
  ).cast<Map<String, dynamic>>().map(CatalogItem.fromJson).toList();

  static Taxonomy get taxonomy => Taxonomy.fromJson(_object('taxonomy'));

  /// Puts the app in the state a signed-in traveller sees: an empty phone, a
  /// freshly seeded backend, a loaded [DataStore] and a session on it — the
  /// same four steps `main.dart` takes at launch.
  static Future<DataStore> installApp({
    Map<String, Object> storage = const <String, Object>{},
    String accountName = 'Tomiris Suleimenova',
    String role = 'traveller',
  }) async {
    // The phone's storage, as `main()` opens it before the first frame. The
    // intro cards count as already seen unless a test asks for them.
    SharedPreferences.setMockInitialValues(<String, Object>{
      LocalStore.introKey: true,
      ...storage,
    });
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    LocalStore.reset();
    await LocalStore.init();
    SettingsController.instance = SettingsController();
    NotesController.instance = NotesController();

    // No asset bundle in a test, and no reason to wait for a demo pause.
    // The read is synchronous because a widget test runs in fake async, where
    // a real file read would never come back.
    MockBackend.readSeed = (String name) async =>
        File('assets/mock/$name.json').readAsStringSync();
    MockBackend.delay = Duration.zero;
    MockBackend.instance.reset();
    await MockBackend.instance.init();

    final DataStore store = DataStore();
    await store.load();
    DataStore.instance = store;

    await signInAs(name: accountName, email: email, role: role);
    return store;
  }

  /// Signs in as somebody, creating the account the first time. Two sides of a
  /// booking are two accounts — a guide cannot book their own tour.
  static Future<void> signInAs({
    required String name,
    required String email,
    String role = 'traveller',
  }) async {
    final AuthController auth = AuthController();
    final bool signedIn = await auth.signIn(email: email, password: password);
    if (!signedIn) {
      await auth.register(
        name: name,
        email: email,
        password: password,
        role: role == 'guide' ? UserRole.guide : UserRole.traveller,
      );
    }
    AuthController.instance = auth;
  }
}
