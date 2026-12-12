import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:localeyes/main.dart';
import 'package:localeyes/widgets/tour_card.dart';

import 'fixtures/seed_data.dart';

/// The feed's search waits for a pause in the typing before it filters, so a
/// long word rebuilds the list once instead of once per letter.
void main() {
  testWidgets('the feed filters after the pause, not on every letter', (
    WidgetTester tester,
  ) async {
    await SeedData.installApp();
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 1600);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const LocalEyesApp());
    await tester.pumpAndSettle();

    final int allTours = tester.widgetList(find.byType(TourCard)).length;
    expect(allTours, greaterThan(1));

    await tester.enterText(find.byType(TextField).first, 'kolsai');

    // Still the whole feed a moment later: the timer has not fired yet.
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.widgetList(find.byType(TourCard)).length, allTours);

    // And filtered once the pause is over.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    final int matching = tester.widgetList(find.byType(TourCard)).length;
    expect(matching, lessThan(allTours));
    expect(matching, greaterThan(0));
  });

  testWidgets('searching collapses the home blocks so the results are up top', (
    WidgetTester tester,
  ) async {
    await SeedData.installApp();
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const LocalEyesApp());
    await tester.pumpAndSettle();

    // Browsing: the home page is all there.
    expect(find.text('Popular nearby'), findsOneWidget);
    expect(find.text('Find travel buddies\nin Almaty'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'kolsai');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    // Searching: the blocks above the results are gone, the matches are not.
    expect(find.text('Popular nearby'), findsNothing);
    expect(find.text('Find travel buddies\nin Almaty'), findsNothing);
    expect(find.text('Your matches'), findsOneWidget);
    expect(find.byType(TourCard), findsWidgets);

    // Clearing brings the home page back.
    await tester.tap(find.widgetWithText(TextButton, 'Reset'));
    await tester.pumpAndSettle();
    expect(find.text('Popular nearby'), findsOneWidget);
  });

  testWidgets('the field keeps the keyboard while the list collapses', (
    WidgetTester tester,
  ) async {
    await SeedData.installApp();
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const LocalEyesApp());
    await tester.pumpAndSettle();

    final Finder field = find.byType(EditableText).first;
    await tester.tap(field);
    await tester.pump();
    await tester.enterText(find.byType(TextField).first, 'kol');

    // The debounce fires and the home blocks go away under the field.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    // Same field, still focused: typing can continue without tapping again.
    final EditableTextState state = tester.state(field);
    expect(state.widget.focusNode.hasFocus, isTrue);
    expect(state.widget.controller.text, 'kol');

    // And it really keeps taking input.
    await tester.enterText(find.byType(TextField).first, 'kolsai');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Your matches'), findsOneWidget);
  });
}
