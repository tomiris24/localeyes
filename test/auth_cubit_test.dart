import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:localeyes/bloc/auth/auth_cubit.dart';
import 'package:localeyes/data/api_client.dart';
import 'package:localeyes/data/auth_api.dart';
import 'package:localeyes/data/local_store.dart';
import 'package:localeyes/models/account.dart';
import 'package:localeyes/state/auth_controller.dart';

import 'fixtures/fake_server.dart';

/// The state machine behind the sign-in form, over a fake server: which
/// states come out, in which order, and what each one carries.
void main() {
  late FakeServer server;
  late AuthController session;
  late AuthCubit cubit;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    LocalStore.reset();
    server = FakeServer();
    session = AuthController(
      api: AuthApi(client: ApiClient(client: server.client())),
    );
    cubit = AuthCubit(session: session);
  });

  tearDown(() => cubit.close());

  test('starts on AuthInitial', () {
    expect(cubit.state, const AuthInitial());
    expect(cubit.state.isBusy, isFalse);
  });

  test('a good password goes loading → success, with the account on it', () async {
    server.addAccount(
      name: 'Tomiris Suleimenova',
      email: 'tomiris@narxoz.kz',
      password: 'secret123',
    );
    final List<AuthState> seen = <AuthState>[];
    cubit.stream.listen(seen.add);

    await cubit.login(email: 'tomiris@narxoz.kz', password: 'secret123');
    // The stream delivers on the next turn of the loop, so give it one.
    await Future<void>.delayed(Duration.zero);

    expect(seen, <AuthState>[
      const AuthLoading(),
      const AuthSuccess(
        username: 'Tomiris Suleimenova',
        email: 'tomiris@narxoz.kz',
      ),
    ]);
    // The session, not the cubit, is what the rest of the app reads.
    expect(session.status, AuthStatus.signedIn);
  });

  test('a wrong password goes loading → error with the server message', () async {
    server.addAccount(
      name: 'Tomiris Suleimenova',
      email: 'tomiris@narxoz.kz',
      password: 'secret123',
    );

    await cubit.login(email: 'tomiris@narxoz.kz', password: 'nope123');

    expect(cubit.state, isA<AuthError>());
    expect((cubit.state as AuthError).message, 'Wrong email or password');
    expect(session.status, AuthStatus.signedOut);
  });

  test('a taken email comes back as an error that carries the code', () async {
    server.addAccount(
      name: 'Tomiris Suleimenova',
      email: 'tomiris@narxoz.kz',
      password: 'secret123',
    );

    await cubit.register(
      name: 'Someone Else',
      email: 'tomiris@narxoz.kz',
      password: 'secret123',
      role: UserRole.traveller,
    );

    expect((cubit.state as AuthError).code, 'email_taken');
  });

  test('an empty field is refused before the server is asked', () async {
    await cubit.login(email: '  ', password: 'secret123');

    expect(cubit.state, const AuthError('Please enter your email'));
    expect(session.status, AuthStatus.unknown, reason: 'nothing was sent');
  });

  test('reset puts the form back to AuthInitial', () async {
    await cubit.login(email: '', password: '');
    expect(cubit.state, isA<AuthError>());

    cubit.reset();
    expect(cubit.state, const AuthInitial());
  });
}
