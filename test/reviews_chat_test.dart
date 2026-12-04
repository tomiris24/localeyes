import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:localeyes/core/app_theme.dart';
import 'package:localeyes/data/api_client.dart';
import 'package:localeyes/data/localeyes_api.dart';
import 'package:localeyes/models/booking.dart';
import 'package:localeyes/models/message.dart';
import 'package:localeyes/models/review.dart';
import 'package:localeyes/models/tour.dart';
import 'package:localeyes/screens/bookings_screen.dart';
import 'package:localeyes/screens/chat_screen.dart';
import 'package:localeyes/state/auth_controller.dart';
import 'package:localeyes/state/data_store.dart';
import 'package:localeyes/widgets/tour_photo.dart';

import 'fixtures/seed_data.dart';

/// A tour published by the signed-in guide account, so it has an owner and
/// can be booked, reviewed and messaged about.
Future<Tour> _publishTour() async {
  final Tour sample = DataStore.instance.tours.first;
  return DataStore.instance.createTour(
    Tour(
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
    ),
  );
}

/// A booking takes two people: the traveller asks, the guide answers. The
/// server refuses a guide booking their own tour, so the test cannot pretend
/// one account is both.
Future<Booking> _bookAndConfirm(Tour tour) async {
  final LocalEyesApi api = LocalEyesApi();

  await _asTraveller();
  final List<Booking> sent = await api.requestBookings(<Map<String, Object?>>[
    <String, Object?>{
      'tourId': tour.id,
      'date': tour.availableDates.first,
      'guests': 1,
    },
  ]);

  await _asGuide();
  final Booking answered =
      await api.setBookingStatus(sent.single.id, BookingStatus.confirmed);

  // The traveller is the one who reviews, so the session ends up theirs.
  await _asTraveller();
  return answered;
}

Future<void> _asTraveller() => SeedData.signInAs(
  name: 'Aruzhan T.',
  email: 'aruzhan@narxoz.kz',
);

Future<void> _asGuide() => SeedData.signInAs(
  name: 'Dias M.',
  email: 'tomiris@narxoz.kz',
  role: 'guide',
);

Future<void> _pumpBookings(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(390, 900);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ChangeNotifierProvider<DataStore>.value(
      value: DataStore.instance,
      child: MaterialApp(theme: AppTheme.light(), home: const BookingsScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('A review is earned', () {
    test('a tour cannot be reviewed without a confirmed booking', () async {
      await SeedData.installApp(accountName: 'Dias M.', role: 'guide');
      final Tour tour = await _publishTour();

      expect(
        () => LocalEyesApi().addReview(tour.id, rating: 5, text: 'Loved it.'),
        throwsA(isA<ApiException>()),
      );
    });

    test('a confirmed booking buys exactly one review', () async {
      await SeedData.installApp(accountName: 'Dias M.', role: 'guide');
      final Tour tour = await _publishTour();
      await _bookAndConfirm(tour);

      final Tour reviewed = await DataStore.instance.reviewTour(
        tour.id,
        rating: 5,
        text: 'Brilliant morning, worth the early start.',
      );

      expect(reviewed.reviewCount, 1);
      expect(reviewed.rating, 5);
      expect(reviewed.reviews.single.text, startsWith('Brilliant morning'));
      // The feed shows the new rating straight away.
      expect(DataStore.instance.tourById(tour.id).reviewCount, 1);

      // The same booking cannot be spent twice.
      expect(
        () => DataStore.instance.reviewTour(
          tour.id,
          rating: 1,
          text: 'Second thoughts about it all.',
        ),
        throwsA(isA<ApiException>()),
      );
    });

    testWidgets('the bookings screen offers the review and takes it', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp(accountName: 'Dias M.', role: 'guide');
      final Tour tour = await _publishTour();
      await _bookAndConfirm(tour);

      await _pumpBookings(tester);
      expect(find.text('Leave a review'), findsOneWidget);

      await tester.tap(find.text('Leave a review'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField),
        'Calm pace and the light was perfect.',
      );
      await tester.tap(find.text('Post the review'));
      await tester.pumpAndSettle();

      expect(DataStore.instance.tourById(tour.id).reviewCount, 1);
      expect(find.text('You reviewed this tour'), findsOneWidget);
    });
  });

  group('Cancelling a booking', () {
    testWidgets('asks first, then marks it cancelled', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp(accountName: 'Dias M.', role: 'guide');
      final Tour tour = await _publishTour();

      // The traveller is the one who can call a request off.
      await _asTraveller();
      await LocalEyesApi().requestBookings(<Map<String, Object?>>[
        <String, Object?>{'tourId': tour.id, 'guests': 1},
      ]);

      await _pumpBookings(tester);
      expect(find.text('Waiting for the guide'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Cancel this request?'), findsOneWidget);

      await tester.tap(find.text('Keep it'));
      await tester.pumpAndSettle();
      expect(find.text('Waiting for the guide'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel it'));
      await tester.pumpAndSettle();

      expect(find.text('Cancelled'), findsOneWidget);
      final List<Booking> mine = await LocalEyesApi().fetchMyBookings();
      expect(mine.single.status, BookingStatus.cancelled);
    });
  });

  group('Chat', () {
    testWidgets('a message reaches the other side and comes back', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp();
      final String me = AuthController.instance.account!.id;
      const String peer = 'u2';

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const ChatScreen(peerId: peer, peerName: 'Dias M.'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Is the 30th still free?');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Is the 30th still free?'), findsOneWidget);

      final List<Message> thread = await LocalEyesApi().fetchMessages(peer);
      expect(thread.single.text, 'Is the 30th still free?');
      expect(thread.single.isMine(me), isTrue);

      // And it shows up in the list of conversations.
      final List<ChatThread> chats = await LocalEyesApi().fetchChats();
      expect(chats.single.peerId, peer);
      expect(chats.single.lastText, 'Is the 30th still free?');
    });

    testWidgets('an empty message is not sent', (WidgetTester tester) async {
      await SeedData.installApp();

      await tester.pumpWidget(
        const MaterialApp(
          home: ChatScreen(peerId: 'u2', peerName: 'Dias M.'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(await LocalEyesApi().fetchMessages('u2'), isEmpty);
    });
  });

  group('A tour photograph', () {
    test('uploaded by a guide comes back as a path on our server', () async {
      await SeedData.installApp(accountName: 'Dias M.', role: 'guide');

      final String path = await LocalEyesApi().uploadPhoto(
        base64Data: 'aGVsbG8=',
        contentType: 'image/png',
      );
      expect(path, startsWith('/uploads/'));
    });

    test('a stored path is resolved against the API host', () {
      ApiClient.shared = ApiClient(baseUrl: 'http://localhost:3000/api');

      expect(
        TourPhoto.urlFor('/uploads/a.png'),
        'http://localhost:3000/uploads/a.png',
      );
      // An asset that ships with the app is left alone.
      expect(
        TourPhoto.urlFor('assets/images/kolsai.jpg'),
        'assets/images/kolsai.jpg',
      );
    });
  });
}
