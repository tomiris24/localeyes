import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:localeyes/main.dart';
import 'package:localeyes/models/tour.dart';
import 'package:localeyes/screens/guide_profile_screen.dart';
import 'package:localeyes/screens/tour_detail_screen.dart';
import 'package:localeyes/widgets/app_bottom_nav.dart';
import 'package:localeyes/widgets/guide_strip.dart';
import 'package:localeyes/widgets/tour_card.dart';

import 'fixtures/seed_data.dart';

const String _guideName = 'Dias M.';

Future<void> _openProfileTab(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(AppBottomNav),
      matching: find.text('Profile'),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpApp(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(const LocalEyesApp());
  await tester.pumpAndSettle();
}

void main() {
  group('A guide account', () {
    testWidgets('sees the same profile, counted from the other side', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp(accountName: _guideName, role: 'guide');
      await _pumpApp(tester);
      await _openProfileTab(tester);

      // Same screen, guide wording.
      expect(find.text('Guide'), findsWidgets);
      // The same three numbers, counted from the other side.
      expect(find.text('Tours'), findsOneWidget);
      expect(find.text('Requests'), findsOneWidget);
      expect(find.text('Bookings'), findsNothing);
      expect(find.text('My tours'), findsOneWidget);
      expect(find.text('My public profile'), findsOneWidget);
      expect(find.text('Saved tours'), findsOneWidget, reason: 'still a user');
      // The traveller's own rows are still there, further down the list.
      await tester.scrollUntilVisible(find.text('Trip notes'), 200);
      expect(find.text('Trip notes'), findsOneWidget);
    });

    testWidgets('opens the page travellers see', (WidgetTester tester) async {
      await SeedData.installApp(accountName: _guideName, role: 'guide');
      await _pumpApp(tester);
      await _openProfileTab(tester);

      await tester.tap(find.text('My public profile'));
      await tester.pumpAndSettle();

      final GuideProfileScreen page = tester.widget<GuideProfileScreen>(
        find.byType(GuideProfileScreen),
      );
      expect(page.isMe, isTrue);
      expect(page.guide.name, _guideName);
      // Nothing published yet, and the page says so instead of inventing it.
      expect(find.text('No tours yet'), findsOneWidget);
    });
  });

  group('A traveller account', () {
    testWidgets('sees the traveller wording and no guide page', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp();
      await _pumpApp(tester);
      await _openProfileTab(tester);

      expect(find.text('Bookings'), findsOneWidget);
      expect(find.text('Meetups'), findsOneWidget);
      expect(find.text('My public profile'), findsNothing);
      expect(find.text('My tours'), findsNothing);
    });
  });

  group('From a tour', () {
    testWidgets('tapping the guide opens their page', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp();
      final Tour tour = SeedData.tours.first;

      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(390, 1400);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const LocalEyesApp());
      await tester.pumpAndSettle();

      // The feed is long enough that the first card starts below the fold.
      for (int i = 0;
          i < 20 && find.byType(TourCard).evaluate().isEmpty;
          i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
        await tester.pumpAndSettle();
      }
      final Finder card = find.byType(TourCard).first;
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      await tester.tap(card);
      await tester.pumpAndSettle();

      final Finder strip = find.byType(GuideStrip);
      await tester.scrollUntilVisible(strip, 300);
      await tester.tap(find.text(tour.guide.name));
      await tester.pumpAndSettle();

      expect(find.byType(GuideProfileScreen), findsOneWidget);
      // Pushed on top of the tour, so the back arrow returns to it.
      expect(
        find.byType(TourDetailScreen, skipOffstage: false),
        findsOneWidget,
      );
    });
  });
}
