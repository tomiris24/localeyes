import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:localeyes/core/app_theme.dart';
import 'package:localeyes/data/analytics.dart';
import 'package:localeyes/data/api_client.dart';
import 'package:localeyes/data/local_store.dart';
import 'package:localeyes/data/localeyes_api.dart';
import 'package:localeyes/main.dart';
import 'package:localeyes/screens/policy_screen.dart';
import 'package:localeyes/state/auth_controller.dart';
import 'package:localeyes/state/notes_controller.dart';
import 'package:localeyes/widgets/app_bottom_nav.dart';

import 'fixtures/seed_data.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(390, 1600);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(const LocalEyesApp());
  await tester.pumpAndSettle();
}

/// Scrolls the screen's main list until [target] is on it. The default
/// `scrollUntilVisible` looks for any Scrollable, and these screens have
/// several.
Future<void> _scrollTo(WidgetTester tester, Finder target) => tester
    .scrollUntilVisible(target, 200, scrollable: find.byType(Scrollable).first);

/// The delete row sits at the end of the page, where the bottom bar can
/// cover it: scrolling it into view is not enough to tap it.
Future<void> _tapDelete(WidgetTester tester) async {
  final Finder row = find.text('Delete my account');
  await _scrollTo(tester, row);
  await tester.drag(find.byType(Scrollable).first, const Offset(0, -140));
  await tester.pumpAndSettle();
  await tester.tap(row);
  await tester.pumpAndSettle();
}

Future<void> _openProfile(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(AppBottomNav),
      matching: find.text('Profile'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('No badge nobody earned', () {
    testWidgets('a new account is shown as not verified', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp();
      await _pumpApp(tester);
      await _openProfile(tester);

      expect(find.text('ID not verified'), findsOneWidget);
      expect(find.text('ID verified'), findsNothing);
      expect(AuthController.instance.account!.isVerified, isFalse);
    });

    testWidgets('the numbers on the profile are counted, not written in', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp();
      await _pumpApp(tester);
      await _openProfile(tester);

      // The old profile claimed 6 trips and a 4.9 rating out of nowhere.
      expect(find.text('Trips'), findsNothing);
      expect(find.text('4.9'), findsNothing);
      expect(find.text('Bookings'), findsOneWidget);
      expect(find.text('Saved'), findsOneWidget);
    });
  });

  group('One name', () {
    testWidgets('the profile shows the name the account was registered with', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp(accountName: 'Inkar Tulegen');
      await _pumpApp(tester);
      await _openProfile(tester);

      expect(find.text('Inkar Tulegen'), findsOneWidget);
      // The old screen kept a second name on the phone, which could differ
      // from the one on every tour and message this account sends.
      expect(find.text('Display name'), findsNothing);
    });
  });

  group('The privacy policy', () {
    testWidgets('is the file in the repository, not a summary of it', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp();
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light(), home: const PolicyScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.text('What we keep on our server'), findsOneWidget);

      await _scrollTo(tester, find.text('Your rights, and how to use them'));
      expect(find.text('Your rights, and how to use them'), findsOneWidget);
    });

    testWidgets('opens from the profile', (WidgetTester tester) async {
      await SeedData.installApp();
      await _pumpApp(tester);
      await _openProfile(tester);

      await _scrollTo(tester, find.text('Privacy policy'));
      await tester.tap(find.text('Privacy policy'));
      // The route is pushed while the document is still being read off the
      // bundle, so the spinner is still turning: pump past the transition
      // rather than waiting for everything to stop.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(PolicyScreen), findsOneWidget);
    });
  });

  group('Deleting an account', () {
    testWidgets('asks first, then removes it and signs out', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp();
      await _pumpApp(tester);
      await _openProfile(tester);

      await _tapDelete(tester);
      expect(find.text('Delete your account?'), findsOneWidget);

      // Saying no changes nothing.
      await tester.tap(find.text('Keep my account'));
      await tester.pumpAndSettle();
      expect(AuthController.instance.status, AuthStatus.signedIn);

      await _tapDelete(tester);
      await tester.tap(find.text('Delete everything'));
      await tester.pumpAndSettle();

      expect(AuthController.instance.status, AuthStatus.signedOut);
      expect(AuthController.instance.account, isNull);
      // The token is gone from the phone as well.
      expect(await LocalStore.readToken(), anyOf(isNull, isEmpty));
    });

    testWidgets('takes the notes kept on the phone with it', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp();
      await NotesController.instance.add('Charyn on Saturday');
      expect(NotesController.instance.notes, isNotEmpty);

      await AuthController.instance.deleteAccount();

      // "We delete your data" has to mean the copy on the device too.
      expect(NotesController.instance.notes, isEmpty);
      expect(LocalStore.notesJson, anyOf(isNull, isEmpty, '[]'));
    });
  });

  group('Analytics', () {
    test('reports an event without blocking or throwing', () async {
      await SeedData.installApp();

      // Goes through the same client the app uses.
      await LocalEyesApi().trackEvent('tour_viewed', <String, String>{
        'category': 'Food',
      });
    });

    test('a server that is not there is not an error for the caller', () async {
      await SeedData.installApp();
      Analytics.api = LocalEyesApi(
        client: ApiClient(baseUrl: 'http://127.0.0.1:1/api'),
      );
      addTearDown(() => Analytics.api = LocalEyesApi());

      // Nothing is awaited and nothing is thrown: the funnel never interrupts
      // whatever the traveller was doing.
      Analytics.track('tour_viewed');
    });
  });
}
