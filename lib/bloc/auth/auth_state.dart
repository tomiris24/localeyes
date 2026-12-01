import 'package:equatable/equatable.dart';

/// Where the sign-in / sign-up form is: nothing tried yet, waiting for the
/// server, in, or refused.
///
/// The states are immutable and compared by value, so the form rebuilds when
/// the answer changes and sits still when it does not.
sealed class AuthState extends Equatable {
  const AuthState();

  /// True while the server is being asked — the button becomes a spinner.
  bool get isBusy => this is AuthLoading;

  @override
  List<Object?> get props => const <Object?>[];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Signed in. Carries only what the screen greets them with — the account
/// itself stays in [AuthController], which owns the session and the token.
class AuthSuccess extends AuthState {
  const AuthSuccess({required this.username, required this.email});

  final String username;
  final String email;

  @override
  List<Object?> get props => <Object?>[username, email];
}

class AuthError extends AuthState {
  const AuthError(this.message, {this.code});

  final String message;

  /// `email_taken`, when the server refused a sign-up because the account is
  /// already there — the screen then offers to sign in instead.
  final String? code;

  @override
  List<Object?> get props => <Object?>[message, code];
}
