import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/mock_backend.dart';
import '../data/analytics.dart';
import '../data/auth_api.dart';
import '../data/localeyes_api.dart';
import '../data/local_store.dart';
import '../models/account.dart';
import 'notes_controller.dart';
import 'settings_controller.dart';

/// Whether anybody is signed in — and whether we know yet.
enum AuthStatus { unknown, signedOut, signedIn }

/// The session: who is signed in, and the token that proves it.
///
/// The token is kept in the Keychain / Keystore ([LocalStore.readToken]), so
/// closing the app does not sign anybody out and a stolen phone backup does
/// not hand over the session. The first thing the app does at launch is ask
/// the server whether that token is still good.
class AuthController extends ChangeNotifier {
  AuthController({AuthApi? api}) : _api = api ?? AuthApi();

  /// The instance the app runs on, the way [DataStore] works.
  static AuthController instance = AuthController();

  static const String _hasAccountKey = LocalStore.hasAccountKey;

  final AuthApi _api;

  AuthStatus _status = AuthStatus.unknown;
  Account? _account;
  String? _error;
  bool _busy = false;

  /// True once somebody has registered on this device. The auth screen then
  /// opens on "Sign in" instead of the sign-up form.
  bool _hasAccount = false;

  AuthStatus get status => _status;
  Account? get account => _account;
  String? get error => _error;
  bool get isBusy => _busy;
  bool get hasAccountOnDevice => _hasAccount;

  /// Reads the stored token and checks it with the server. Called once, at
  /// launch, before anything else is shown.
  Future<void> restore() async {
    final SharedPreferences prefs = await LocalStore.init();
    _hasAccount = prefs.getBool(_hasAccountKey) ?? false;
    final String? token = await LocalStore.readToken();

    if (token == null || token.isEmpty) {
      _settle(AuthStatus.signedOut);
      return;
    }

    try {
      _account = await _api.me(token);
      _settle(AuthStatus.signedIn);
    } on ApiException {
      // Expired or rejected: start clean rather than keep a dead token.
      await LocalStore.clearToken();
      _api.forgetToken();
      _settle(AuthStatus.signedOut);
    }
  }

  /// Which of the two forms is in flight, for the funnel line below.
  bool _registering = false;

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) {
    _registering = true;
    return _run(
      () => _api.register(
        name: name,
        email: email,
        password: password,
        role: role,
      ),
    );
  }

  Future<bool> signIn({required String email, required String password}) {
    _registering = false;
    return _run(() => _api.signIn(email: email, password: password));
  }

  /// A one-time code and the password it buys. Comes back signed in: by then
  /// the address and the new password have both just been proved.
  Future<bool> resetPassword({
    required String email,
    required String code,
    required String password,
  }) {
    _registering = false;
    return _run(
      () => _api.resetPassword(email: email, code: code, password: password),
    );
  }

  /// Asks for the code. The answer is the same whether or not the address has
  /// an account, so there is nothing here to tell them apart by.
  Future<String> forgotPassword({required String email}) =>
      _api.forgotPassword(email: email);

  /// Re-reads the account from the server — after publishing a local
  /// profile, say, when `localId` has just appeared on it.
  Future<void> refresh() async {
    final String? token = await LocalStore.readToken();
    if (token == null || token.isEmpty) return;
    try {
      _account = await _api.me(token);
      notifyListeners();
    } on ApiException {
      // Keep what we have: a refresh is never worth signing somebody out.
    }
  }

  /// Takes a freshly returned account — after the profile was edited, say.
  void adopt(Account account) {
    _account = account;
    notifyListeners();
  }

  /// Deletes the account on the server, then signs out. Everything the
  /// account owned goes with it — see the privacy policy.
  Future<void> deleteAccount() async {
    await LocalEyesApi().deleteAccount();
    // The notes and the name this phone kept were the deleted account's.
    await NotesController.instance.clear();
    SettingsController.instance.reload();
    await signOut();
  }

  Future<void> signOut() async {
    await LocalStore.clearToken();
    _api.forgetToken();
    _account = null;
    _error = null;
    _settle(AuthStatus.signedOut);
  }

  /// The one path both forms take: show the spinner, call the server, keep the
  /// token, or hand the message back to the form.
  Future<bool> _run(Future<Session> Function() call) async {
    _busy = true;
    _error = null;
    notifyListeners();

    try {
      final Session session = await call();
      Analytics.track(_registering ? 'signed_up' : 'signed_in');
      final SharedPreferences prefs = await LocalStore.init();
      await LocalStore.writeToken(session.token);
      await prefs.setBool(_hasAccountKey, true);
      _hasAccount = true;
      _account = session.account;
      _busy = false;
      _settle(AuthStatus.signedIn);
      return true;
    } on ApiException catch (error) {
      _error = error.message;
      _errorCode = error.code;
      _busy = false;
      // A refused attempt still answers the gate's question: nobody is in.
      _settle(AuthStatus.signedOut);
      return false;
    }
  }

  String? _errorCode;

  /// `email_taken` — the account is already there, so the screen offers to
  /// sign in instead of trying to create a second one.
  String? get errorCode => _errorCode;

  void clearError() {
    if (_error == null) return;
    _error = null;
    _errorCode = null;
    notifyListeners();
  }

  void _settle(AuthStatus status) {
    _status = status;
    notifyListeners();
  }
}
