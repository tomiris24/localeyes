import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:localeyes/main.dart';
import 'package:localeyes/models/account.dart';
import 'package:localeyes/screens/plans_screen.dart';
import 'package:localeyes/providers/auth_controller.dart';
import 'package:localeyes/widgets/app_bottom_nav.dart';

import 'fixtures/seed_data.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(const LocalEyesApp());
  await tester.pumpAndSettle();
}

Future<void> _openProfileTab(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(AppBottomNav),
      matching: find.text('Profile'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Plans', () {
    testWidgets('only a guide is offered a tier', (WidgetTester tester) async {
      await SeedData.installApp(accountName: 'Aruzhan T.');
      await _pumpApp(tester);
      await _openProfileTab(tester);

      // A traveller never pays for a tier, so the row is not there at all.
      expect(find.text('Plans'), findsNothing);
    });

    testWidgets('a guide reaches the plans from the profile', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp(accountName: 'Dias M.', role: 'guide');
      await _pumpApp(tester);
      await _openProfileTab(tester);

      expect(find.text('Plans'), findsOneWidget);
      await tester.tap(find.text('Plans'));
      await tester.pumpAndSettle();

      expect(find.byType(PlansScreen), findsOneWidget);
      expect(find.text('Listed'), findsWidgets);
      expect(find.text('Pro'), findsWidgets);
      expect(find.text('\$19 / month'), findsOneWidget);
    });

    testWidgets('the sheet shows the email the payment is matched by', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp(accountName: 'Dias M.', role: 'guide');
      await _pumpApp(tester);
      await _openProfileTab(tester);
      await tester.tap(find.text('Plans'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('I have paid for Pro'));
      await tester.pumpAndSettle();

      // A transfer carries no account id, so the address is the reference —
      // which is the reason the app asks for one at sign-up.
      expect(find.text('Put this in the transfer comment'), findsOneWidget);
      expect(find.text('tomiris@narxoz.kz'), findsOneWidget);
    });

    testWidgets('saying "I have paid" does not grant the plan', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp(accountName: 'Dias M.', role: 'guide');
      await _pumpApp(tester);
      await _openProfileTab(tester);
      await tester.tap(find.text('Plans'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('I have paid for Pro'));
      await tester.pumpAndSettle();

      // The sheet says where the money goes before asking for anything.
      expect(find.textContaining('Kaspi transfer'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Sent 14:20, card ••7788');
      await tester.tap(find.text('Send for checking'));
      await tester.pumpAndSettle();

      // This is the whole point: the claim is recorded and nothing else
      // moves. The account is still free until somebody finds the transfer.
      expect(AuthController.instance.account?.plan, AccountPlan.free);
      expect(find.textContaining('checking your payment'), findsOneWidget);
      expect(find.text('I have paid for Pro'), findsNothing);
    });
  });
}
