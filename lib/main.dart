import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'bloc/auth/auth_cubit.dart';
import 'bloc/cart/cart_bloc.dart';
import 'core/app_theme.dart';
import 'data/api_client.dart';
import 'data/local_store.dart';
import 'data/localeyes_api.dart';
import 'models/account.dart';
import 'screens/auth_gate.dart';
import 'state/app_state.dart';
import 'state/auth_controller.dart';
import 'state/data_store.dart';
import 'state/notes_controller.dart';
import 'state/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStore.init();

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
  final CartBloc _cart = CartBloc();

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
      _cart.add(const ClearCartEvent());
      return;
    }
    if (account.id == _hydratedFor) return;
    // A different account on the same phone: the same rule.
    if (_hydratedFor != null) _cart.add(const ClearCartEvent());

    _hydratedFor = account.id;
    _appState.hydrate(account);
    _api.fetchMyMeetups().then(_appState.setMeetups).catchError(_ignore);
  }

  /// A bookmark that did not reach the server is not worth a dialog: the
  /// screen already shows what the traveller tapped, and the next change
  /// sends the whole list again.
  static void _ignore(Object error) {
    if (error is! ApiException) throw error;
  }

  @override
  void dispose() {
    AuthController.instance.removeListener(_onAccountChanged);
    _appState.dispose();
    _cart.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The cart and the sign-in form are BLoC; everything else is still a
    // ChangeNotifier behind `provider`.
    return MultiBlocProvider(
      providers: [
        BlocProvider<CartBloc>.value(value: _cart),
        BlocProvider<AuthCubit>(create: (BuildContext context) => AuthCubit()),
      ],
      child: ChangeNotifierProvider<DataStore>.value(
        value: DataStore.instance,
        child: ChangeNotifierProvider<AuthController>.value(
          value: AuthController.instance,
          child: ChangeNotifierProvider<NotesController>.value(
            value: NotesController.instance,
            child: ChangeNotifierProvider<SettingsController>.value(
              value: SettingsController.instance,
              child: AppScope(
                notifier: _appState,
                child: Consumer<SettingsController>(
                  builder:
                      (
                        BuildContext context,
                        SettingsController settings,
                        Widget? child,
                      ) => MaterialApp(
                        title: 'LocalEyes',
                        debugShowCheckedModeBanner: false,
                        // Both themes ship. The switch on the profile wins;
                        // until it is touched the app follows the phone.
                        theme: AppTheme.light(),
                        darkTheme: AppTheme.dark(),
                        themeMode: settings.themeMode,
                        home: const AuthGate(),
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
