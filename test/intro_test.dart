import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:localeyes/data/local_store.dart';
import 'package:localeyes/main.dart';
import 'package:localeyes/screens/home_shell.dart';
import 'package:localeyes/screens/intro_screen.dart';

import 'fixtures/seed_data.dart';

/// A phone that has never run the app: the intro flag is not set.
Future<void> _firstLaunch(WidgetTester tester) async {
  await SeedData.installApp(
    storage: <String, Object>{LocalStore.introKey: false},
  );
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const LocalEyesApp());
  await tester.pumpAndSettle();
}

void main() {
  group('The intro', () {
    testWidgets('opens on the first launch and names the + button', (
      WidgetTester tester,
    ) async {
      await _firstLaunch(tester);

      expect(find.byType(IntroScreen), findsOneWidget);
      expect(find.byType(HomeShell), findsNothing);

      // Three cards, and the last one is the one the tester asked for: where
      // the features behind the "+" live.
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('The + button holds the rest'), findsOneWidget);

      await tester.tap(find.text('Start exploring'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeShell), findsOneWidget);
    });

    testWidgets('can be skipped, and does not come back', (
      WidgetTester tester,
    ) async {
      await _firstLaunch(tester);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeShell), findsOneWidget);

      // The phone remembers: a second launch goes straight to the feed.
      expect(LocalStore.introSeen, isTrue);
    });

    testWidgets('a phone that has seen it goes straight to the feed', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp();
      await tester.pumpWidget(const LocalEyesApp());
      await tester.pumpAndSettle();

      expect(find.byType(IntroScreen), findsNothing);
      expect(find.byType(HomeShell), findsOneWidget);
    });
  });
}
