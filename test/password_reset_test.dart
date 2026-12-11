import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:localeyes/data/auth_api.dart';
import 'package:localeyes/main.dart';
import 'package:localeyes/screens/auth_screen.dart';
import 'package:localeyes/screens/forgot_password_sheet.dart';
import 'package:localeyes/screens/home_shell.dart';
import 'package:localeyes/providers/auth_controller.dart';

import 'fixtures/seed_data.dart';

/// Signed out, on the sign-in form, the way somebody who forgot their
/// password arrives.
Future<void> _pumpSignedOut(WidgetTester tester) async {
  await SeedData.installApp();
  await AuthController.instance.signOut();

  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(390, 900);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(const LocalEyesApp());
  await tester.pumpAndSettle();
}

void main() {
  group('Forgot password', () {
    testWidgets('the link is on the sign-in form and opens the sheet', (
      WidgetTester tester,
    ) async {
      await _pumpSignedOut(tester);

      expect(find.byType(AuthScreen), findsOneWidget);
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();

      expect(find.byType(ForgotPasswordSheet), findsOneWidget);
      // What is promised is a code, never a password in an email.
      expect(find.textContaining('six-digit code'), findsOneWidget);
    });

    testWidgets('a code and a new password sign the account back in', (
      WidgetTester tester,
    ) async {
      await _pumpSignedOut(tester);

      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Email'),
        'tomiris@narxoz.kz',
      );
      await tester.tap(find.text('Send me a code'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Code from the email'),
        '424242',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'New password'),
        'new-secret-9',
      );
      await tester.tap(find.text('Set new password'));
      await tester.pumpAndSettle();

      expect(AuthController.instance.status, AuthStatus.signedIn);
      expect(find.byType(HomeShell), findsOneWidget);
    });

    test('the server never says whether an address is registered', () async {
      await SeedData.installApp();
      final AuthApi api = AuthApi();

      final String known = await api.forgotPassword(
        email: 'tomiris@narxoz.kz',
      );
      final String unknown = await api.forgotPassword(
        email: 'nobody@narxoz.kz',
      );

      // Same answer either way, or the endpoint becomes a way of listing who
      // has an account here.
      expect(known, unknown);
    });

    test('a wrong code changes nothing', () async {
      await SeedData.installApp();
      final AuthApi api = AuthApi();
      await api.forgotPassword(email: 'tomiris@narxoz.kz');

      await expectLater(
        api.resetPassword(
          email: 'tomiris@narxoz.kz',
          code: '000000',
          password: 'another-one',
        ),
        throwsA(isA<Object>()),
      );

      // The old password still works.
      await api.signIn(email: 'tomiris@narxoz.kz', password: 'secret123');
    });
  });
}
