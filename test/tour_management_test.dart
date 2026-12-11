import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:localeyes/main.dart';
import 'package:localeyes/models/tour.dart';
import 'package:localeyes/screens/my_tours_screen.dart';
import 'package:localeyes/screens/tour_editor_screen.dart';
import 'package:localeyes/providers/auth_controller.dart';
import 'package:localeyes/providers/data_store.dart';
import 'package:localeyes/widgets/app_bottom_nav.dart';

import 'fixtures/seed_data.dart';

const String _guideName = 'Dias M.';

Future<void> _pumpApp(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(390, 1600);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(const LocalEyesApp());
  await tester.pumpAndSettle();
}

Future<void> _openMyTours(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(AppBottomNav),
      matching: find.text('Profile'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('My tours'));
  await tester.pumpAndSettle();
}

Future<void> _fill(WidgetTester tester, String label, String value) async {
  final Finder field = find.widgetWithText(TextFormField, label);
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

/// Fills the editor with a tour that passes every rule.
Future<void> _fillValidTour(
  WidgetTester tester, {
  String title = 'Koktobe at sunset, slow pace',
  String price = '45',
}) async {
  await _fill(tester, 'Title', title);
  await _fill(tester, 'Where', 'Koktobe, Almaty');
  await _fill(tester, 'Price per person, \$', price);
  await _fill(tester, 'How long', 'Evening · 3 h');
  await _fill(
    tester,
    'What happens on it',
    'We ride up before the light turns and walk down through the orchard.',
  );
  await _fill(tester, 'Add a date', 'Sat 29 Nov');
  await tester.tap(find.widgetWithText(OutlinedButton, 'Add'));
  await tester.pumpAndSettle();
}

/// Taps a button on the editor.
///
/// The floating SnackBar from the previous step sits over the bottom of the
/// screen, so it is given its four seconds first — otherwise the tap lands on
/// the message instead of the button.
Future<void> _tapButton(WidgetTester tester, String label) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();

  final Finder button = find.widgetWithText(ElevatedButton, label);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  group('Publishing', () {
    testWidgets('a guide publishes a tour and it lands in the feed', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp(accountName: _guideName, role: 'guide');
      await _pumpApp(tester);
      await _openMyTours(tester);

      expect(find.text('No tours yet'), findsOneWidget);

      await tester.tap(find.widgetWithText(FloatingActionButton, 'New tour'));
      await tester.pumpAndSettle();
      await _fillValidTour(tester);
      await _tapButton(tester, 'Publish tour');

      // Back on the list, with the tour on it.
      expect(find.byType(MyToursScreen), findsOneWidget);
      expect(find.text('Koktobe at sunset, slow pace'), findsOneWidget);

      final String accountId = AuthController.instance.account!.id;
      final List<Tour> mine = DataStore.instance.toursOwnedBy(accountId);
      expect(mine.single.title, 'Koktobe at sunset, slow pace');
      expect(mine.single.pricePerPerson, 45);
      expect(mine.single.availableDates, <String>['Sat 29 Nov']);
      // The server owns the guide block: it is the account, not the form.
      expect(mine.single.guide.name, _guideName);
      expect(mine.single.isOwnedBy(accountId), isTrue);

      // And the feed has it, because the store is the same object.
      expect(
        DataStore.instance.tours.any((Tour tour) => tour.id == mine.single.id),
        isTrue,
      );
    });

    testWidgets('an empty form publishes nothing and says why', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp(accountName: _guideName, role: 'guide');
      await _pumpApp(tester);
      await _openMyTours(tester);

      await tester.tap(find.widgetWithText(FloatingActionButton, 'New tour'));
      await tester.pumpAndSettle();
      await _tapButton(tester, 'Publish tour');

      expect(find.text('At least 4 characters'), findsOneWidget);
      expect(find.text('Set a price'), findsOneWidget);
      expect(find.text('At least 20 characters'), findsOneWidget);
      expect(find.text('Add at least one date'), findsOneWidget);
      expect(find.byType(TourEditorScreen), findsOneWidget, reason: 'stays');

      final String accountId = AuthController.instance.account!.id;
      expect(DataStore.instance.toursOwnedBy(accountId), isEmpty);
    });
  });

  group('Managing', () {
    testWidgets('editing a tour changes it everywhere', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp(accountName: _guideName, role: 'guide');
      await _pumpApp(tester);
      await _openMyTours(tester);

      await tester.tap(find.widgetWithText(FloatingActionButton, 'New tour'));
      await tester.pumpAndSettle();
      await _fillValidTour(tester);
      await _tapButton(tester, 'Publish tour');

      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await _fill(tester, 'Title', 'Koktobe at sunset, with coffee');
      await _fill(tester, 'Price per person, \$', '60');
      await _tapButton(tester, 'Save changes');

      final String accountId = AuthController.instance.account!.id;
      final Tour saved = DataStore.instance.toursOwnedBy(accountId).single;
      expect(saved.title, 'Koktobe at sunset, with coffee');
      expect(saved.pricePerPerson, 60);
      expect(find.text('Koktobe at sunset, with coffee'), findsOneWidget);
    });

    testWidgets('deleting asks first, then takes the tour down', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp(accountName: _guideName, role: 'guide');
      await _pumpApp(tester);
      await _openMyTours(tester);

      await tester.tap(find.widgetWithText(FloatingActionButton, 'New tour'));
      await tester.pumpAndSettle();
      await _fillValidTour(tester);
      await _tapButton(tester, 'Publish tour');

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Take this tour down?'), findsOneWidget);

      // Saying no keeps it.
      await tester.tap(find.text('Keep it'));
      await tester.pumpAndSettle();
      final String accountId = AuthController.instance.account!.id;
      expect(DataStore.instance.toursOwnedBy(accountId), hasLength(1));

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Take it down'));
      await tester.pumpAndSettle();

      expect(DataStore.instance.toursOwnedBy(accountId), isEmpty);
      expect(find.text('No tours yet'), findsOneWidget);
    });
  });

  group('A traveller', () {
    testWidgets('is not offered a tour to publish', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp();
      await _pumpApp(tester);

      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();

      expect(find.text('New tour'), findsNothing);
      expect(find.text('Become a local'), findsOneWidget);
    });

    testWidgets('a guide is', (WidgetTester tester) async {
      await SeedData.installApp(accountName: _guideName, role: 'guide');
      await _pumpApp(tester);

      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();

      expect(find.text('New tour'), findsOneWidget);
    });
  });
}
