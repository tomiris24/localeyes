import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:localeyes/providers/cart_controller.dart';
import 'package:localeyes/main.dart';
import 'package:localeyes/models/tour.dart';
import 'package:localeyes/screens/profile_screen.dart';
import 'package:localeyes/screens/tour_detail_screen.dart';
import 'package:localeyes/providers/app_state.dart';
import 'package:localeyes/providers/auth_controller.dart';
import 'package:localeyes/widgets/app_bottom_nav.dart';
import 'package:localeyes/widgets/cart_badge_button.dart';
import 'package:localeyes/widgets/tour_card.dart';

import 'fixtures/seed_data.dart';

/// Screen sizes we promise to support: from a small iPhone SE to a desktop window.
const List<Size> _sizes = <Size>[
  Size(320, 568), // iPhone SE (1st gen) — the hardest case
  Size(360, 640), // small Android
  Size(390, 844), // iPhone 14
  Size(430, 932), // iPhone 15 Pro Max
  Size(768, 1024), // iPad portrait
  Size(1280, 800), // tablet landscape / desktop window
];

Future<void> _setSize(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

/// One detail screen with the two stores it reads from above it: the saved
/// tours and the cart, exactly as `main.dart` stacks them.
Widget _detail(Tour tour) => MultiProvider(
  providers: <ChangeNotifierProvider<ChangeNotifier>>[
    ChangeNotifierProvider<CartController>(
      create: (BuildContext context) => CartController(),
    ),
    ChangeNotifierProvider<AppState>(
      create: (BuildContext context) => AppState(),
    ),
  ],
  child: MaterialApp(home: TourDetailScreen(tour: tour)),
);

/// Taps a tab by its label.
///
/// Scoped to the bar on purpose: "Profile" and "Map" also appear as titles
/// on the screens themselves, so a bare [find.text] matches two widgets.
Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(AppBottomNav), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

/// Opens the saved list the way a traveller does now: the profile tab, then
/// the "Saved tours" row. It used to be a tab of its own.
Future<void> _openSaved(WidgetTester tester) async {
  await _openTab(tester, 'Profile');
  // The profile is a lazy ListView, so on a short screen the row is not
  // built yet. Scroll the profile's own scrollable, not whichever one the
  // other tabs happen to have left in the IndexedStack.
  await tester.scrollUntilVisible(
    find.text('Saved tours'),
    120,
    scrollable: find
        .descendant(
          of: find.byType(ProfileScreen),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.tap(find.text('Saved tours'));
  await tester.pumpAndSettle();
}

/// Taps the first tour card.
///
/// The feed opens on a photograph now, so the first card starts below the
/// fold on a phone: it has to be scrolled into view before it can be tapped.
/// Brings the tour feed on screen and returns the first card in it.
///
/// The feed sits below the greeting, the categories and the "For you" row, so
/// on a phone it is not built until the page is scrolled.
Future<Finder> _firstTourCard(WidgetTester tester) async {
  for (int i = 0; i < 20 && find.byType(TourCard).evaluate().isEmpty; i++) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
    await tester.pumpAndSettle();
  }
  final Finder card = find.byType(TourCard).first;
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  return card;
}

Future<void> _tapFirstTour(WidgetTester tester) async {
  final Finder card = await _firstTourCard(tester);
  await tester.tap(card);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    await SeedData.installApp();
  });

  group('No RenderFlex overflow', () {
    for (final Size size in _sizes) {
      testWidgets(
        'home, map, profile and saved at ${size.width}x${size.height}',
        (WidgetTester tester) async {
          await _setSize(tester, size);
          await tester.pumpWidget(const LocalEyesApp());
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // Map tab.
          await _openTab(tester, 'Map');
          expect(tester.takeException(), isNull);

          // Profile tab.
          await _openTab(tester, 'Profile');
          expect(tester.takeException(), isNull);

          // Saved tours now open from the profile instead of a tab.
          await _openSaved(tester);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets('every tour detail at ${size.width}x${size.height}', (
        WidgetTester tester,
      ) async {
        await _setSize(tester, size);

        for (final Tour tour in SeedData.tours) {
          await tester.pumpWidget(_detail(tour));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: tour.title);

          // Open every tab of the detail screen.
          for (final String tab in <String>['Route', 'Reviews', 'About']) {
            final Finder tabFinder = find.text(tab);
            await tester.ensureVisible(tabFinder);
            await tester.pumpAndSettle();
            await tester.tap(tabFinder);
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason: '$tab · ${tour.title}',
            );
          }

          // Scroll the whole page: an overflow below the fold still counts.
          await tester.dragUntilVisible(
            find.text('Travellers'),
            find.byType(SingleChildScrollView).first,
            const Offset(0, -220),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'bottom · ${tour.title}',
          );
        }
      });
    }
  });

  group('Interactivity', () {
    testWidgets('bookmark badge saves a tour and the saved list shows it', (
      WidgetTester tester,
    ) async {
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(const LocalEyesApp());
      await tester.pumpAndSettle();

      // Nothing is saved on a fresh account: the bookmark on a card is what
      // puts a tour on the list.
      final Finder card = await _firstTourCard(tester);
      await tester.tap(
        find.descendant(
          of: card,
          matching: find.byIcon(Icons.bookmark_outline_rounded),
        ),
      );
      await tester.pumpAndSettle();

      await _openSaved(tester);
      expect(find.byType(TourCard), findsOneWidget);

      // Un-save it from the saved screen.
      await tester.tap(find.byIcon(Icons.bookmark_rounded).first);
      await tester.pumpAndSettle();
      expect(find.byType(TourCard), findsNothing);
      expect(find.text('Nothing saved yet'), findsOneWidget);
    });

    testWidgets('group size changes the total price in the sticky bar', (
      WidgetTester tester,
    ) async {
      await _setSize(tester, const Size(390, 844));
      final Tour tour = SeedData.tours.first;

      await tester.pumpWidget(_detail(tour));
      await tester.pumpAndSettle();

      // Default is 2 travellers.
      expect(
        find.text('\$${(tour.pricePerPerson * 2).toStringAsFixed(0)}'),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(find.text('Travellers'), 300);
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();

      expect(
        find.text('\$${(tour.pricePerPerson * 3).toStringAsFixed(0)}'),
        findsOneWidget,
      );
    });

    testWidgets('adding to cart fills the cart badge', (
      WidgetTester tester,
    ) async {
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(const LocalEyesApp());
      await tester.pumpAndSettle();

      await _tapFirstTour(tester);

      await tester.tap(find.text('Add to cart'));
      await tester.pumpAndSettle();

      // Back via the AppBar arrow.
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // The feed scrolls as a whole, so the bar with the cart is above the
      // fold after the drag that reached the card.
      await tester.dragUntilVisible(
        find.byType(CartBadgeButton),
        find.byType(Scrollable).first,
        const Offset(0, 200),
      );
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('signing out empties the cart', (WidgetTester tester) async {
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(const LocalEyesApp());
      await tester.pumpAndSettle();

      await _tapFirstTour(tester);
      await tester.tap(find.text('Add to cart'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      final CartController cart = Provider.of<CartController>(
        tester.element(find.byType(MaterialApp)),
        listen: false,
      );
      expect(cart.items, isNotEmpty);

      // What one person put in the cart is not the next person's to send.
      await AuthController.instance.signOut();
      await tester.pumpAndSettle();
      expect(cart.items, isEmpty);
    });
  });

  group('Navigation', () {
    testWidgets('tapping a tour pushes the detail screen with its data', (
      WidgetTester tester,
    ) async {
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(const LocalEyesApp());
      await tester.pumpAndSettle();

      expect(find.byType(TourDetailScreen), findsNothing);

      // The feed passes the whole Tour object to the pushed screen.
      final Tour tour = SeedData.tours.first;
      await _tapFirstTour(tester);

      final TourDetailScreen detail = tester.widget<TourDetailScreen>(
        find.byType(TourDetailScreen),
      );
      expect(detail.tour.id, tour.id);
      expect(find.text(tour.summary), findsOneWidget);
      expect(find.text(tour.category), findsOneWidget);
      expect(
        find.text('\$${tour.pricePerPerson.toStringAsFixed(0)}'),
        findsOneWidget,
      );
    });

    testWidgets('both back buttons pop back to the feed', (
      WidgetTester tester,
    ) async {
      await _setSize(tester, const Size(390, 844));

      for (final String how in <String>['appbar', 'body']) {
        await tester.pumpWidget(const LocalEyesApp());
        await tester.pumpAndSettle();

        await _tapFirstTour(tester);
        expect(find.byType(TourDetailScreen), findsOneWidget, reason: how);

        if (how == 'appbar') {
          await tester.tap(find.byType(BackButton));
        } else {
          final Finder button = find.widgetWithText(
            OutlinedButton,
            'Back to tours',
          );
          await tester.scrollUntilVisible(button, 400);
          await tester.tap(button);
        }
        await tester.pumpAndSettle();

        expect(find.byType(TourDetailScreen), findsNothing, reason: how);
        expect(find.byType(TourCard), findsWidgets, reason: how);
      }
    });

    testWidgets('coming back keeps the tab and the search text', (
      WidgetTester tester,
    ) async {
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(const LocalEyesApp());
      await tester.pumpAndSettle();

      // Type a search, open a tour, come back: the text is still there.
      await tester.enterText(find.byType(TextField).first, 'canyon');
      await tester.pumpAndSettle();

      await _tapFirstTour(tester);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // The feed is scrolled where it was left, and a ListView does not keep
      // off-screen rows built, so the search row has to be brought back.
      for (int i = 0; i < 20 && find.text('canyon').evaluate().isEmpty; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, 300));
        await tester.pumpAndSettle();
      }
      expect(find.text('canyon'), findsOneWidget);
    });
  });
}
