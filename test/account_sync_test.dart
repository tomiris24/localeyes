import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:localeyes/data/mock_backend.dart';
import 'package:localeyes/data/localeyes_api.dart';
import 'package:localeyes/main.dart';
import 'package:localeyes/models/account.dart';
import 'package:localeyes/models/booking.dart';
import 'package:localeyes/models/review.dart';
import 'package:localeyes/models/local_person.dart';
import 'package:localeyes/models/meetup.dart';
import 'package:localeyes/models/tour.dart';
import 'package:localeyes/screens/bookings_screen.dart';
import 'package:localeyes/screens/meetups_screen.dart';
import 'package:localeyes/providers/app_state.dart';
import 'package:localeyes/providers/auth_controller.dart';
import 'package:localeyes/providers/data_store.dart';
import 'package:localeyes/widgets/app_bottom_nav.dart';
import 'package:localeyes/widgets/tour_card.dart';

import 'fixtures/seed_data.dart';

Future<void> _pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 1400),
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(const LocalEyesApp());
  await tester.pumpAndSettle();
}

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(AppBottomNav), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

/// The account as the server knows it right now.
Future<Map<String, dynamic>> _accountOnServer() async {
  final LocalEyesApi api = LocalEyesApi();
  final Account account = await api.updateAccount();
  return <String, dynamic>{
    'savedTourIds': account.savedTourIds,
    'savedLocalIds': account.savedLocalIds,
    'interests': account.interests,
  };
}

void main() {
  group('The bookmark lives on the account', () {
    testWidgets('saving a tour writes it to the server', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp();
      await _pumpApp(tester);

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
      await tester.tap(
        find.descendant(
          of: card,
          matching: find.byIcon(Icons.bookmark_outline_rounded),
        ),
      );
      await tester.pumpAndSettle();

      final Tour saved = DataStore.instance.tours.first;
      final Map<String, dynamic> account = await _accountOnServer();
      expect(account['savedTourIds'], contains(saved.id));
    });

    testWidgets('a second sign-in gets the list back', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp();
      final AppState app = AppState();

      // What the server already has for this account.
      await LocalEyesApi().saveSaved(
        tourIds: <String>{'t1', 't2'},
        localIds: <String>{'l3'},
      );
      await AuthController.instance.refresh();
      app.hydrate(AuthController.instance.account!);

      expect(app.savedIds, <String>{'t1', 't2'});
      expect(app.savedLocalIds, <String>{'l3'});
    });
  });

  group('Interests', () {
    testWidgets('are stored on the account, not on the phone', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp();
      await _pumpApp(tester);
      await _openTab(tester, 'Profile');

      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'Coffee'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10)); // close the sheet
      await tester.pumpAndSettle();

      final Map<String, dynamic> account = await _accountOnServer();
      expect(account['interests'], contains('Coffee'));
      expect(find.text('Coffee'), findsWidgets);
    });
  });

  group('Booking a tour', () {
    testWidgets('the cart sends a request the guide can answer', (
      WidgetTester tester,
    ) async {
      // A guide with a tour of their own, and a traveller to book it: two
      // accounts, because the server refuses to let one be both.
      await SeedData.installApp(accountName: 'Dias M.', role: 'guide');
      final LocalEyesApi api = LocalEyesApi();
      final Tour published = await DataStore.instance.createTour(
        _draftTour(DataStore.instance.tours.first),
      );

      await SeedData.signInAs(name: 'Aruzhan T.', email: 'aruzhan@narxoz.kz');
      final List<Booking> sent = await api.requestBookings(
        <Map<String, Object?>>[
          <String, Object?>{
            'tourId': published.id,
            'date': published.availableDates.first,
            'guests': 2,
          },
        ],
      );

      expect(sent.single.status, BookingStatus.pending);
      expect(sent.single.total, published.pricePerPerson * 2);

      // The guide sees it and confirms.
      await SeedData.signInAs(
        name: 'Dias M.',
        email: 'tomiris@narxoz.kz',
        role: 'guide',
      );
      final List<Booking> incoming = await api.fetchIncomingBookings();
      expect(incoming.single.tourId, published.id);

      final Booking answered = await api.setBookingStatus(
        incoming.single.id,
        BookingStatus.confirmed,
      );
      expect(answered.status, BookingStatus.confirmed);

      // And the traveller's own list shows the answer.
      await SeedData.signInAs(name: 'Aruzhan T.', email: 'aruzhan@narxoz.kz');
      final List<Booking> mine = await api.fetchMyBookings();
      expect(mine.single.status, BookingStatus.confirmed);
    });

    testWidgets('a guide cannot book their own tour', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp(accountName: 'Dias M.', role: 'guide');
      final Tour published = await DataStore.instance.createTour(
        _draftTour(DataStore.instance.tours.first),
      );

      // Booking it would earn the guide a confirmed booking, and a confirmed
      // booking is what buys a review. That is the loophole this closes.
      await expectLater(
        LocalEyesApi().requestBookings(<Map<String, Object?>>[
          <String, Object?>{'tourId': published.id, 'guests': 1},
        ]),
        throwsA(isA<ApiException>()),
      );
    });

    testWidgets('a booking cannot be bigger than the group size', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp(accountName: 'Dias M.', role: 'guide');
      final Tour published = await DataStore.instance.createTour(
        _draftTour(DataStore.instance.tours.first),
      );

      await SeedData.signInAs(name: 'Aruzhan T.', email: 'aruzhan@narxoz.kz');
      await expectLater(
        LocalEyesApi().requestBookings(<Map<String, Object?>>[
          <String, Object?>{
            'tourId': published.id,
            'date': published.availableDates.first,
            'guests': published.maxGuests + 1,
          },
        ]),
        throwsA(isA<ApiException>()),
      );
    });

    testWidgets('the bookings screen lists what came back', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp(accountName: 'Dias M.', role: 'guide');
      final Tour published = await DataStore.instance.createTour(
        _draftTour(DataStore.instance.tours.first),
      );

      // A traveller books it, then the guide opens their incoming list.
      await SeedData.signInAs(name: 'Aruzhan T.', email: 'aruzhan@narxoz.kz');
      await LocalEyesApi().requestBookings(<Map<String, Object?>>[
        <String, Object?>{
          'tourId': published.id,
          'date': published.availableDates.first,
          'guests': 1,
        },
      ]);
      await SeedData.signInAs(
        name: 'Dias M.',
        email: 'tomiris@narxoz.kz',
        role: 'guide',
      );

      await tester.pumpWidget(
        const MaterialApp(home: BookingsScreen(incoming: true)),
      );
      await tester.pumpAndSettle();

      expect(find.text(published.title), findsOneWidget);
      expect(find.text('Confirm'), findsOneWidget);

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(find.text('Confirmed'), findsOneWidget);
    });
  });

  group('Changing your name', () {
    testWidgets('reaches the records that kept a copy of the old one', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp(accountName: 'Dias M.', role: 'guide');
      final LocalEyesApi api = LocalEyesApi();
      final Tour published = await DataStore.instance.createTour(
        _draftTour(DataStore.instance.tours.first),
      );
      expect(published.guide.name, 'Dias M.');

      // A traveller books it, so there is a second copy of a name about.
      await SeedData.signInAs(name: 'Aruzhan T.', email: 'aruzhan@narxoz.kz');
      await api.requestBookings(<Map<String, Object?>>[
        <String, Object?>{
          'tourId': published.id,
          'date': published.availableDates.first,
          'guests': 1,
        },
      ]);

      final Account renamed = await api.updateAccount(name: 'Aruzhan Tulegen');
      expect(renamed.name, 'Aruzhan Tulegen');

      // The booking the guide reads carries the new name, not the old one.
      final List<Booking> mine = await api.fetchMyBookings();
      expect(mine.single.travellerName, 'Aruzhan Tulegen');

      // And the guide renaming themselves moves the name on their tour.
      await SeedData.signInAs(
        name: 'Dias M.',
        email: 'tomiris@narxoz.kz',
        role: 'guide',
      );
      await api.updateAccount(name: 'Dias Mukanov');
      final List<Tour> tours = await api.fetchTours();
      final Tour updated = tours.firstWhere((Tour t) => t.id == published.id);
      expect(updated.guide.name, 'Dias Mukanov');
    });
  });

  group('Meeting a local', () {
    testWidgets('the request is a record both sides can see', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp();
      final LocalPerson person = DataStore.instance.people.first;

      final Meetup sent = await DataStore.instance.sendMeetupRequest(
        localId: person.id,
        when: 'Sat, evening',
        meetingPlace: 'Arbat, by the fountain',
        message: 'Coffee and a walk, if you are around.',
      );
      expect(sent.status, MeetupStatus.pending);
      // The name on it is the account's: the app does not send one.
      expect(sent.travellerName, AuthController.instance.account?.name);

      final List<Meetup> mine = await LocalEyesApi().fetchMyMeetups();
      expect(mine.single.id, sent.id);

      await tester.pumpWidget(const MaterialApp(home: MeetupsScreen()));
      await tester.pumpAndSettle();
      expect(find.text(person.name), findsOneWidget);
      expect(find.text('Waiting for a reply'), findsOneWidget);
    });
  });

  group('Becoming a local', () {
    testWidgets('the profile is published and the Locals tab has it', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp();
      final int before = DataStore.instance.people.length;

      final LocalPerson published = await DataStore.instance
          .publishLocalProfile(<String, Object?>{
            'name': 'Tomiris S.',
            'age': 22,
            'neighbourhood': 'Medeu',
            'oneLiner': 'Coffee, long walks and the bazaar before ten.',
            'interests': <String>['Coffee'],
            'hangouts': <Map<String, Object?>>[
              <String, Object?>{'kind': 'coffee', 'note': ''},
            ],
            'availability': 'today',
            'usualTimes': 'weekday evenings',
            'cost': 'coffee',
          });

      expect(published.name, 'Tomiris S.');
      expect(DataStore.instance.people.length, before + 1);
      expect(
        DataStore.instance.people.any((LocalPerson p) => p.id == published.id),
        isTrue,
      );

      // The account now knows it has a local profile, so the incoming
      // requests screen is reachable.
      await AuthController.instance.refresh();
      expect(AuthController.instance.account!.isLocal, isTrue);
    });
  });

  group('Without a session', () {
    test('the server refuses to book', () async {
      await SeedData.installApp();
      await AuthController.instance.signOut();

      expect(
        () => LocalEyesApi().requestBookings(<Map<String, Object?>>[
          <String, Object?>{'tourId': 't1', 'guests': 1},
        ]),
        throwsA(isA<ApiException>()),
      );
    });
  });
}

/// A tour draft built off a seeded one, so the editor's shape is not repeated
/// in every test.
Tour _draftTour(Tour sample) => Tour(
  id: '',
  title: 'Koktobe at sunset, slow pace',
  area: 'Koktobe, Almaty',
  image: sample.image,
  imageCredit: '',
  category: 'Photography',
  pricePerPerson: 45,
  rating: 0,
  reviewCount: 0,
  duration: 'Evening · 3 h',
  tags: const <String>['Easy'],
  summary: 'We ride up before the light turns and walk down after.',
  included: const <String>[],
  route: const <RouteStop>[],
  facts: sample.facts,
  guide: sample.guide,
  reviews: const <Review>[],
  availableDates: const <String>['Sat 29 Nov'],
);
