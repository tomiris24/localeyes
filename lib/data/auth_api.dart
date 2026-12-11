import '../models/account.dart';
import 'mock_backend.dart';

/// What a sign-in or a sign-up answers with: the account, and the token every
/// later call carries. In this build the token is simply the account id —
/// there is no server to sign anything.
class Session {
  const Session({required this.account, required this.token});

  final Account account;
  final String token;
}

/// Accounts: register, sign in, and "is this token still good?".
class AuthApi {
  AuthApi({MockBackend? backend}) : _db = backend ?? MockBackend.instance;

  final MockBackend _db;

  Future<Session> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async => _session(
    await _db.register(
      name: name,
      email: email,
      password: password,
      role: role.name,
    ),
  );

  Future<Session> signIn({
    required String email,
    required String password,
  }) async => _session(await _db.signIn(email: email, password: password));

  /// "I forgot my password". A real backend mails the code and says nothing
  /// about whether the address has an account; this one has no post office,
  /// so it shows the code instead.
  Future<String> forgotPassword({required String email}) async {
    final String code = await _db.forgotPassword(email);
    return 'Demo build: your one-time code is $code.';
  }

  /// The code and the new password. Comes back signed in, because by then
  /// both the address and the new password have just been proved.
  Future<Session> resetPassword({
    required String email,
    required String code,
    required String password,
  }) async => _session(
    await _db.resetPassword(email: email, code: code, password: password),
  );

  /// The token the app kept from last time.
  Future<Account> me(String token) async =>
      Account.fromJson(await _db.accountForToken(token));

  Session _session(Map<String, dynamic> body) => Session(
    account: Account.fromJson(body),
    token: body['id'] as String? ?? '',
  );

  void forgetToken() => _db.signOut();
}
