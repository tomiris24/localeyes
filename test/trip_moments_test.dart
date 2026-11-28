import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:localeyes/core/app_theme.dart';
import 'package:localeyes/data/local_store.dart';
import 'package:localeyes/models/trip_moment.dart';
import 'package:localeyes/screens/trip_moments_screen.dart';
import 'package:localeyes/state/moments_controller.dart';

const List<Size> _sizes = <Size>[
  Size(320, 568), // iPhone SE (1st gen) — the hardest case
  Size(390, 844), // iPhone 14
  Size(768, 1024), // iPad portrait
];

final TripMoment _kokTobe = TripMoment(
  id: '1',
  photoPath: '/tmp/localeyes-test/kok-tobe.jpg',
  caption: 'Kok-Tobe at golden hour',
  takenAt: DateTime(2026, 11, 24, 14, 30, 15),
  latitude: 43.238949,
  longitude: 76.889709,
  accuracy: 12.4,
);

/// Opens the screen over a diary that already has [moments] in it.
Future<MomentsController> _pump(
  WidgetTester tester, {
  List<TripMoment> moments = const <TripMoment>[],
  Size size = const Size(390, 844),
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues(<String, Object>{
    LocalStore.momentsKey: jsonEncode(<Map<String, dynamic>>[
      for (final TripMoment moment in moments) moment.toJson(),
    ]),
  });
  LocalStore.reset();
  await LocalStore.init();

  final MomentsController diary = MomentsController();
  await tester.pumpWidget(
    ChangeNotifierProvider<MomentsController>.value(
      value: diary,
      child: MaterialApp(
        theme: AppTheme.light(),
        home: const TripMomentsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return diary;
}

void main() {
  group('TripMoment', () {
    test('survives a round trip through JSON', () {
      final TripMoment back = TripMoment.fromJson(_kokTobe.toJson());

      expect(back.id, _kokTobe.id);
      expect(back.caption, _kokTobe.caption);
      expect(back.takenAt, _kokTobe.takenAt);
      expect(back.latitude, _kokTobe.latitude);
      expect(back.accuracy, _kokTobe.accuracy);
    });

    test('formats the coordinates, accuracy and time for the row', () {
      expect(_kokTobe.coordinatesLabel, '43.2389° N, 76.8897° E');
      expect(_kokTobe.accuracyLabel, '± 12.4 m');
      expect(_kokTobe.timeLabel, '24 Nov 2026 · 14:30');
    });

    test('a moment saved without a fix says so instead of showing zeros', () {
      final TripMoment indoors = TripMoment(
        id: '2',
        photoPath: '/tmp/none.jpg',
        caption: 'No signal',
        takenAt: DateTime(2026, 11, 24),
      );

      expect(indoors.hasLocation, isFalse);
      expect(indoors.coordinatesLabel, 'No location saved');
      expect(indoors.accuracyLabel, '—');
    });
  });

  group('The diary on the phone', () {
    testWidgets('what was saved is still there on the next launch', (
      WidgetTester tester,
    ) async {
      final MomentsController diary = await _pump(tester);
      expect(diary.isEmpty, isTrue);

      await diary.add(_kokTobe);
      await tester.pumpAndSettle();
      expect(find.text('Kok-Tobe at golden hour'), findsOneWidget);

      // A second launch reads the same JSON off the phone.
      final MomentsController reopened = MomentsController();
      expect(reopened.moments.single.caption, 'Kok-Tobe at golden hour');
      expect(reopened.moments.single.latitude, 43.238949);
    });

    testWidgets('newest entry comes first', (WidgetTester tester) async {
      final MomentsController diary = await _pump(
        tester,
        moments: <TripMoment>[_kokTobe],
      );

      await diary.add(
        TripMoment(
          id: '3',
          photoPath: '/tmp/none.jpg',
          caption: 'Green Bazaar',
          takenAt: DateTime(2026, 11, 25, 9),
        ),
      );

      expect(diary.moments.first.caption, 'Green Bazaar');
    });

    testWidgets('deleting an entry offers an UNDO that puts it back', (
      WidgetTester tester,
    ) async {
      final MomentsController diary = await _pump(
        tester,
        moments: <TripMoment>[_kokTobe],
      );

      // The diary sits below the form, so the row has to be scrolled to.
      await tester.ensureVisible(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();
      expect(diary.isEmpty, isTrue);

      await tester.tap(find.text('UNDO'));
      await tester.pumpAndSettle();
      expect(diary.moments.single.id, _kokTobe.id);
    });

    testWidgets('an empty diary still shows the form and a placeholder', (
      WidgetTester tester,
    ) async {
      await _pump(tester);

      expect(find.text('No photo yet'), findsOneWidget);
      expect(find.text('Take photo'), findsOneWidget);
      expect(find.text('Pick gallery'), findsOneWidget);
      expect(find.text('Fetch current GPS location'), findsOneWidget);
      expect(find.text('Nothing saved yet'), findsOneWidget);
      // Nothing to read yet: every line is a dash, not a zero.
      expect(find.text('—'), findsNWidgets(4));
    });

    testWidgets('saving without a photo says so and writes nothing', (
      WidgetTester tester,
    ) async {
      final MomentsController diary = await _pump(tester);

      await tester.tap(find.text('Save entry to diary'));
      await tester.pumpAndSettle();

      expect(find.text('Take or pick a photo first.'), findsOneWidget);
      expect(diary.isEmpty, isTrue);
    });
  });

  group('No RenderFlex overflow', () {
    for (final Size size in _sizes) {
      testWidgets('the diary at ${size.width}x${size.height}', (
        WidgetTester tester,
      ) async {
        await _pump(tester, moments: <TripMoment>[_kokTobe], size: size);

        await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    }
  });
}
