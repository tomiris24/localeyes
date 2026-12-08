import '../models/account.dart';
import '../models/app_feedback.dart';
import '../models/json.dart';
import '../models/booking.dart';
import '../models/catalog_item.dart';
import '../models/meetup.dart';
import '../models/message.dart';
import '../models/plan_offer.dart';
import '../models/local_person.dart';
import '../models/spot.dart';
import '../models/taxonomy.dart';
import '../models/tour.dart';
import 'api_client.dart';

/// Every call the app makes to its own backend, in one place.
///
/// The screens never see a URL or a JSON map: they ask for tours and get
/// [Tour]s. Milestone 1 read the same objects out of Dart files in this
/// folder; now they come out of MongoDB.
class LocalEyesApi {
  LocalEyesApi({ApiClient? client}) : _client = client ?? ApiClient.shared;

  final ApiClient _client;

  String get baseUrl => _client.baseUrl;

  Future<List<Tour>> fetchTours({
    String? category,
    String? query,
    String? ownerId,
  }) async {
    final List<Map<String, dynamic>> body = await _client.getList(
      '/tours',
      query: <String, String>{
        if (category != null && category != 'All') 'category': category,
        if (query != null && query.isNotEmpty) 'q': query,
        if (ownerId != null && ownerId.isNotEmpty) 'ownerId': ownerId,
      },
    );
    return body.map(Tour.fromJson).toList();
  }

  /// Publishes a tour. The server fills in the guide block from the signed-in
  /// account, so a tour cannot claim to be run by somebody else.
  Future<Tour> createTour(Tour tour) async =>
      Tour.fromJson(await _client.post('/tours', body: tour.toEditJson()));

  Future<Tour> updateTour(Tour tour) async => Tour.fromJson(
    await _client.put('/tours/${tour.id}', body: tour.toEditJson()),
  );

  Future<void> deleteTour(String id) => _client.delete('/tours/$id');

  Future<Tour> fetchTour(String id) async =>
      Tour.fromJson(await _client.getObject('/tours/$id'));

  Future<List<LocalPerson>> fetchLocals() async {
    final List<Map<String, dynamic>> body = await _client.getList('/locals');
    return body.map(LocalPerson.fromJson).toList();
  }

  Future<List<Spot>> fetchSpots() async {
    final List<Map<String, dynamic>> body = await _client.getList('/spots');
    return body.map(Spot.fromJson).toList();
  }

  Future<List<CatalogItem>> fetchCatalog() async {
    final List<Map<String, dynamic>> body = await _client.getList('/catalog');
    return body.map(CatalogItem.fromJson).toList();
  }

  Future<Taxonomy> fetchTaxonomy() async =>
      Taxonomy.fromJson(await _client.getObject('/taxonomy'));

  /// Pull-to-refresh: the server invents the new row, so two phones refreshing
  /// the catalog end up with the same list.
  Future<CatalogItem> addCatalogItem() async =>
      CatalogItem.fromJson(await _client.post('/catalog'));

  /// "Reset catalog" — back to the rows the database was seeded with.
  Future<List<CatalogItem>> resetCatalog() async {
    final List<Map<String, dynamic>> body = await _client.postList(
      '/catalog/reset',
    );
    return body.map(CatalogItem.fromJson).toList();
  }

  Future<void> deleteCatalogItem(String id) => _client.delete('/catalog/$id');

  /// UNDO after a swipe: the same row, with the id it had before.
  Future<CatalogItem> restoreCatalogItem(CatalogItem item) async =>
      CatalogItem.fromJson(
        await _client.post(
          '/catalog',
          body: <String, Object?>{
            'id': item.id,
            'title': item.title,
            'category': item.category,
            'rating': item.rating,
            'price': item.price,
          },
        ),
      );

  // --- The signed-in account ---------------------------------------------

  /// The bookmark lists, kept on the account so a new phone finds them again.
  Future<void> saveSaved({
    required Set<String> tourIds,
    required Set<String> localIds,
  }) async {
    await _client.put(
      '/me/saved',
      body: <String, Object?>{
        'tourIds': tourIds.toList(),
        'localIds': localIds.toList(),
      },
    );
  }

  Future<Account> updateAccount({
    String? name,
    List<String>? interests,
    String? bio,
    List<String>? languages,
  }) async {
    final Map<String, dynamic> body = await _client.patch(
      '/me',
      body: <String, Object?>{
        'name': ?name,
        'interests': ?interests,
        'bio': ?bio,
        'languages': ?languages,
      },
    );
    return Account.fromJson(
      body['user'] as Map<String, dynamic>? ?? const <String, dynamic>{},
    );
  }

  // --- Reviews, chat and photographs --------------------------------------

  /// Leaves a review. The server checks there is a confirmed booking behind
  /// it, which is what makes the ratings in this app worth reading.
  Future<Tour> addReview(
    String tourId, {
    required int rating,
    required String text,
    String country = '',
  }) async => Tour.fromJson(
    await _client.post(
      '/tours/$tourId/reviews',
      body: <String, Object?>{
        'rating': rating,
        'text': text,
        'country': country,
      },
    ),
  );

  /// The traveller calls their own request off.
  Future<Booking> cancelBooking(String id) async =>
      Booking.fromJson(await _client.deleteObject('/bookings/$id'));

  Future<List<ChatThread>> fetchChats() async {
    final List<Map<String, dynamic>> body = await _client.getList('/chats');
    return body.map(ChatThread.fromJson).toList();
  }

  Future<List<Message>> fetchMessages(String peerId) async {
    final List<Map<String, dynamic>> body = await _client.getList(
      '/chats/$peerId',
    );
    return body.map(Message.fromJson).toList();
  }

  Future<Message> sendMessage(String peerId, String text) async =>
      Message.fromJson(
        await _client.post(
          '/chats/$peerId',
          body: <String, Object?>{'text': text},
        ),
      );

  /// Uploads a photograph and returns the path to store on the tour.
  Future<String> uploadPhoto({
    required String base64Data,
    required String contentType,
  }) async {
    final Map<String, dynamic> body = await _client.post(
      '/uploads',
      body: <String, Object?>{'data': base64Data, 'contentType': contentType},
    );
    return asString(body['path']);
  }

  /// One line in the funnel. See [Analytics] for what may be sent.
  Future<void> trackEvent(String name, Map<String, String> props) async {
    await _client.post(
      '/events',
      body: <String, Object?>{'name': name, 'props': props},
    );
  }

  /// The right to be forgotten: the account and everything that points at it.
  Future<void> deleteAccount() => _client.delete('/me');

  // --- Bookings -----------------------------------------------------------

  /// What the cart sends: one request per tour in it. The server reads the
  /// price off the tour, so the phone cannot name its own.
  Future<List<Booking>> requestBookings(
    List<Map<String, Object?>> items,
  ) async {
    final List<Map<String, dynamic>> body = await _client.postList(
      '/bookings',
      body: <String, Object?>{'items': items},
    );
    return body.map(Booking.fromJson).toList();
  }

  Future<List<Booking>> fetchMyBookings() async {
    final List<Map<String, dynamic>> body = await _client.getList(
      '/me/bookings',
    );
    return body.map(Booking.fromJson).toList();
  }

  /// What came in for the tours this guide runs.
  Future<List<Booking>> fetchIncomingBookings() async {
    final List<Map<String, dynamic>> body = await _client.getList(
      '/me/bookings/incoming',
    );
    return body.map(Booking.fromJson).toList();
  }

  Future<Booking> setBookingStatus(String id, BookingStatus status) async =>
      Booking.fromJson(
        await _client.patch(
          '/bookings/$id',
          body: <String, Object?>{'status': status.name},
        ),
      );

  // --- Meetups ------------------------------------------------------------

  Future<List<Meetup>> fetchMyMeetups() async {
    final List<Map<String, dynamic>> body = await _client.getList(
      '/me/meetups',
    );
    return body.map(Meetup.fromJson).toList();
  }

  Future<List<Meetup>> fetchIncomingMeetups() async {
    final List<Map<String, dynamic>> body = await _client.getList(
      '/me/meetups/incoming',
    );
    return body.map(Meetup.fromJson).toList();
  }

  Future<Meetup> setMeetupStatus(String id, MeetupStatus status) async =>
      Meetup.fromJson(
        await _client.patch(
          '/meetups/$id',
          body: <String, Object?>{'status': status.name},
        ),
      );

  // --- Plans --------------------------------------------------------------

  /// The tiers and where to send the transfer. Public, so a guide can see
  /// the price before deciding.
  Future<PlanCatalog> fetchPlans() async =>
      PlanCatalog.fromJson(await _client.getObject('/plans'));

  /// "I have paid for this tier." Opens a request; it grants nothing until
  /// the transfer has been matched on our side.
  Future<PlanRequest> requestPlan({
    required AccountPlan plan,
    required String note,
  }) async => PlanRequest.fromJson(
    await _client.post(
      '/plans/request',
      body: <String, Object?>{'plan': plan.name, 'note': note},
    ),
  );

  /// "Here is what I think of the app." Goes to the admin page, not to a
  /// guide: this is about LocalEyes itself.
  Future<AppFeedback> sendAppFeedback({
    required String text,
    int? rating,
  }) async => AppFeedback.fromJson(
    await _client.post(
      '/feedback',
      body: <String, Object?>{'text': text, 'rating': rating},
    ),
  );

  /// Everything this account has already written about the app, newest first.
  Future<List<AppFeedback>> fetchMyAppFeedback() async {
    final List<Map<String, dynamic>> body = await _client.getList(
      '/feedback/mine',
    );
    return body.map(AppFeedback.fromJson).toList();
  }

  /// The last request this account made, or null if it never made one.
  Future<PlanRequest?> fetchMyPlanRequest() async {
    final Map<String, dynamic> body = await _client.getObject('/plans/request');
    return body.isEmpty ? null : PlanRequest.fromJson(body);
  }

  /// "Become a local": publishes the profile the Locals tab lists.
  Future<LocalPerson> publishLocalProfile(Map<String, Object?> profile) async =>
      LocalPerson.fromJson(await _client.put('/me/local', body: profile));

  /// Sends the meetup form. The local answers it from their own profile.
  ///
  /// The name on the request is the account's, filled in by the server — the
  /// app cannot introduce somebody under a name they did not register with.
  Future<Meetup> sendMeetupRequest({
    required String localId,
    required String when,
    required String meetingPlace,
    required String message,
  }) async => Meetup.fromJson(
    await _client.post(
      '/locals/$localId/meetups',
      body: <String, Object?>{
        'when': when,
        'meetingPlace': meetingPlace,
        'message': message,
      },
    ),
  );
}
