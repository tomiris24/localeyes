import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:localeyes/main.dart';
import 'package:localeyes/models/account.dart';
import 'package:localeyes/screens/home_shell.dart';
import 'package:localeyes/providers/auth_controller.dart';

import 'fixtures/seed_data.dart';

/// The two accounts `assets/mock/accounts.json` ships, so a demo can start by
/// signing in instead of filling in the registration form.
void main() {
  group('The seeded accounts', () {
    testWidgets('the traveller signs in and lands on the feed', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp();
      await AuthController.instance.signOut();

      final bool signedIn = await AuthController.instance.signIn(
        email: 'demo@localeyes.kz',
        password: '123456',
      );

      expect(signedIn, isTrue);
      final Account account = AuthController.instance.account!;
      expect(account.role, UserRole.traveller);
      expect(account.savedTourIds, isNotEmpty, reason: 'bookmarks to show');
      expect(account.interests, isNotEmpty);

      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const LocalEyesApp());
      await tester.pumpAndSettle();

      expect(find.byType(HomeShell), findsOneWidget);
    });

    testWidgets('the guide signs in as a guide', (WidgetTester tester) async {
      await SeedData.installApp();
      await AuthController.instance.signOut();

      final bool signedIn = await AuthController.instance.signIn(
        email: 'guide@localeyes.kz',
        password: '123456',
      );

      expect(signedIn, isTrue);
      expect(AuthController.instance.account?.role, UserRole.guide);
    });

    testWidgets('a wrong password is still refused', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp();
      await AuthController.instance.signOut();

      expect(
        await AuthController.instance.signIn(
          email: 'demo@localeyes.kz',
          password: 'nope',
        ),
        isFalse,
      );
    });
  });
}
