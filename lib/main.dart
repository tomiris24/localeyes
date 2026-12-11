import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'data/mock_backend.dart';
import 'data/deep_links.dart';
import 'data/local_store.dart';
import 'data/localeyes_api.dart';
import 'models/account.dart';
import 'screens/auth_gate.dart';
import 'providers/app_state.dart';
import 'providers/auth_controller.dart';
import 'providers/cart_controller.dart';
import 'providers/data_store.dart';
import 'providers/notes_controller.dart';
import 'providers/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStore.init();
  // The data the app runs on: the demo rows from assets/mock/, plus whatever
  // has been created on this phone.
  await MockBackend.instance.init();

  runApp(const LocalEyesApp());
}

/// LocalEyes — a marketplace that helps travellers choose the right local
/// guide, and helps independent guides get steady bookings.
class LocalEyesApp extends StatefulWidget {
  const LocalEyesApp({super.key});

  @override
  State<LocalEyesApp> createState() => _LocalEyesAppState();
}

class _LocalEyesAppState extends State<LocalEyesApp> {
  final LocalEyesApi _api = LocalEyesApi();
  final CartController _cart = CartController();

  /// The navigator a deep link pushes on, since a link arrives without a
  /// BuildContext.
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late final DeepLinks _deepLinks = DeepLinks(navigatorKey: _navigatorKey);

  late final AppState _appState = AppState(
    onSavedChanged: (Set<String> tourIds, Set<String> localIds) => _api
        .saveSaved(tourIds: tourIds, localIds: localIds)
        .catchError(_ignore),
    onInterestsChanged: (Set<String> interests) => _api
        .updateAccount(interests: interests.toList())
        .then(AuthController.instance.adopt)
        .catchError(_ignore),
  );

  /// The account the shared lists were last filled from.
  String? _hydratedFor;

  @override
  void initState() {
    super.initState();
    AuthController.instance.addListener(_onAccountChanged);
    _onAccountChanged();
    // narxoz://store/product/<id> — see lib/data/deep_links.dart.
    _deepLinks.start();
  }

  /// Everything shared follows the account: it is filled when somebody signs
  /// in and emptied when they sign out.
  void _onAccountChanged() {
    final Account? account = AuthController.instance.account;
    if (account == null) {
      _hydratedFor = null;
      _appState.clear();
      // What was in the cart was this person's; the next one to sign in on
      // this phone starts with an empty one.
      _cart.clear();
      return;
    }
    if (account.id == _hydratedFor) return;
    // A different account on the same phone: the same rule.
    if (_hydratedFor != null) _cart.clear();

    _hydratedFor = account.id;
    _appState.hydrate(account);
    _api.fetchMyMeetups().then(_appState.setMeetups).catchError(_ignore);
  }

  /// A bookmark the backend refused is not worth a dialog: the screen already
  /// shows what the traveller tapped, and the next change sends the whole
  /// list again.
  static void _ignore(Object error) {
    if (error is! ApiException) throw error;
  }

  @override
  void dispose() {
    AuthController.instance.removeListener(_onAccountChanged);
    _deepLinks.dispose();
    _appState.dispose();
    _cart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // One way to reach state everywhere: every store below is a
    // ChangeNotifier, and screens read them with `context.watch` in `build`
    // and `context.read` in a callback.
    return MultiProvider(
      providers: <ChangeNotifierProvider<ChangeNotifier>>[
        ChangeNotifierProvider<DataStore>.value(value: DataStore.instance),
        ChangeNotifierProvider<AuthController>.value(
          value: AuthController.instance,
        ),
        ChangeNotifierProvider<NotesController>.value(
          value: NotesController.instance,
        ),
        ChangeNotifierProvider<SettingsController>.value(
          value: SettingsController.instance,
        ),
        ChangeNotifierProvider<AppState>.value(value: _appState),
        ChangeNotifierProvider<CartController>.value(value: _cart),
      ],
      child: Consumer<SettingsController>(
        builder:
            (BuildContext context, SettingsController settings, Widget? child) =>
                MaterialApp(
                  title: 'LocalEyes',
                  debugShowCheckedModeBanner: false,
                  navigatorKey: _navigatorKey,
                  // Both themes ship. The switch on the profile wins; until it
                  // is touched the app follows the phone.
                  theme: AppTheme.light(),
                  darkTheme: AppTheme.dark(),
                  themeMode: settings.themeMode,
                  home: const AuthGate(),
                ),
      ),
    );
  }
}
