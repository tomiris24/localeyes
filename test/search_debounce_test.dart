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
}
