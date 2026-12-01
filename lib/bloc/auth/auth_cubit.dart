import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/account.dart';
import '../../state/auth_controller.dart';
import 'auth_state.dart';

export 'auth_state.dart';

/// The state machine behind the sign-in / sign-up form.
///
/// It owns what the *screen* needs — waiting, refused, in — and nothing else.
/// The session itself (the account and the token in the Keychain) stays in
/// [AuthController], so there is still one place that knows who is signed in;
/// the gate watches that controller and swaps the screen by itself once this
/// cubit reaches [AuthSuccess].
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({AuthController? session})
    : _session = session ?? AuthController.instance,
      super(const AuthInitial());

  final AuthController _session;

  Future<void> login({required String email, required String password}) async {
    final String? complaint = _check(email, password);
    if (complaint != null) {
      emit(AuthError(complaint));
      return;
    }

    emit(const AuthLoading());
    _settle(await _session.signIn(email: email.trim(), password: password));
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    final String? complaint = _check(email, password);
    if (complaint != null) {
      emit(AuthError(complaint));
      return;
    }

    emit(const AuthLoading());
    _settle(
      await _session.register(
        name: name.trim(),
        email: email.trim(),
        password: password,
        role: role,
      ),
    );
  }

  /// Back to a blank form — after signing out, or when the traveller switches
  /// between the two forms and the old red line no longer applies.
  void reset() {
    if (state is AuthInitial) return;
    _session.clearError();
    emit(const AuthInitial());
  }

  /// One exit for both forms: the account the controller now holds, or the
  /// message the server sent back.
  void _settle(bool ok) {
    if (isClosed) return;

    final Account? account = _session.account;
    if (ok && account != null) {
      emit(AuthSuccess(username: account.name, email: account.email));
      return;
    }
    emit(
      AuthError(
        _session.error ?? 'Could not reach LocalEyes. Try again.',
        code: _session.errorCode,
      ),
    );
  }

  /// The last guard before the network call: the form validates the same two
  /// fields, but nothing stops another screen calling [login] directly.
  static String? _check(String email, String password) {
    if (email.trim().isEmpty) return 'Please enter your email';
    if (password.isEmpty) return 'Please enter your password';
    return null;
  }
}
