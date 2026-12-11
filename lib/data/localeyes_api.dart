import '../models/account.dart';
import '../models/app_feedback.dart';
import '../models/booking.dart';
import '../models/catalog_item.dart';
import '../models/local_person.dart';
import '../models/meetup.dart';
import '../models/message.dart';
import '../models/plan_offer.dart';
import '../models/spot.dart';
import '../models/taxonomy.dart';
import '../models/tour.dart';
import 'mock_backend.dart';

/// Everything the app asks the backend for, in one place.
///
/// The screens never see a JSON map: they ask for tours and get [Tour]s. What
/// answers is [MockBackend] — the demo data in `assets/mock/` plus whatever
/// has been created on this phone.
class LocalEyesApi {
  LocalEyesApi({MockBackend? backend}) : _db = backend ?? MockBackend.instance;

  final MockBackend _db;

  // --- Tours --------------------------------------------------------------

  Future<List<Tour>> fetchTours({
    String? category,
    String? query,
    String? ownerId,
  }) async => (await _db.fetchTours(
    category: category,
    query: query,
    ownerId: ownerId,
  )).map(Tour.fromJson).toList();

  Future<Tour> fetchTour(String id) async => Tour.fromJson(await _db.fetchTour(id));

  Future<Tour> createTour(Tour tour) async =>
      Tour.fromJson(await _db.createTour(tour.toEditJson()));

  Future<Tour> updateTour(Tour tour) async =>
      Tour.fromJson(await _db.updateTour(tour.id, tour.toEditJson()));

  Future<void> deleteTour(String id) => _db.deleteTour(id);

  /// Leaves a review. The backend checks there is a confirmed booking behind
  /// it, which is what makes the ratings in this app worth reading.
  Future<Tour> addReview(
    String tourId, {
    required int rating,
    required String text,
    String country = '',
  }) async => Tour.fromJson(
    await _db.addReview(tourId, rating: rating, text: text, country: country),
  );

  // --- Lists the whole app reads -----------------------------------------

  Future<List<LocalPerson>> fetchLocals() async =>
      (await _db.fetchLocals()).map(LocalPerson.fromJson).toList();

  Future<List<Spot>> fetchSpots() async =>
      (await _db.fetchSpots()).map(Spot.fromJson).toList();

  Future<List<CatalogItem>> fetchCatalog() async =>
      (await _db.fetchCatalog()).map(CatalogItem.fromJson).toList();

  Future<Taxonomy> fetchTaxonomy() async =>
      Taxonomy.fromJson(await _db.fetchTaxonomy());

  Future<CatalogItem> addCatalogItem() async =>
      CatalogItem.fromJson(await _db.addCatalogItem());

  Future<List<CatalogItem>> resetCatalog() async =>
      (await _db.resetCatalog()).map(CatalogItem.fromJson).toList();

  Future<void> deleteCatalogItem(String id) => _db.deleteCatalogItem(id);

  /// UNDO after a swipe: the same row, with the id it had before.
  Future<CatalogItem> restoreCatalogItem(CatalogItem item) async =>
      CatalogItem.fromJson(
        await _db.restoreCatalogItem(<String, dynamic>{
          'id': item.id,
          'title': item.title,
          'category': item.category,
          'rating': item.rating,
          'price': item.price,
        }),
      );

  // --- The signed-in account ---------------------------------------------

  /// The bookmark lists, kept on the account rather than on the screen.
  Future<void> saveSaved({
    required Set<String> tourIds,
    required Set<String> localIds,
  }) => _db.saveSaved(
    tourIds: tourIds.toList(),
    localIds: localIds.toList(),
  );

  Future<Account> updateAccount({
    String? name,
    List<String>? interests,
    String? bio,
    List<String>? languages,
  }) async => Account.fromJson(
    await _db.updateAccount(<String, dynamic>{
      'name': name,
      'interests': interests,
      'bio': bio,
      'languages': languages,
    }),
  );

  /// The right to be forgotten: the account and everything that points at it.
  Future<void> deleteAccount() => _db.deleteAccount();

  /// "Become a local": publishes the profile the Locals tab lists.
  Future<LocalPerson> publishLocalProfile(Map<String, Object?> profile) async =>
      LocalPerson.fromJson(
        await _db.publishLocalProfile(Map<String, dynamic>.of(profile)),
      );

  // --- Bookings -----------------------------------------------------------

  /// What the cart sends: one request per tour in it.
  Future<List<Booking>> requestBookings(
    List<Map<String, Object?>> items,
  ) async => (await _db.requestBookings(<Map<String, dynamic>>[
    for (final Map<String, Object?> item in items)
      Map<String, dynamic>.of(item),
  ])).map(Booking.fromJson).toList();

  Future<List<Booking>> fetchMyBookings() async =>
      (await _db.fetchMyBookings()).map(Booking.fromJson).toList();

  /// What came in for the tours this guide runs.
  Future<List<Booking>> fetchIncomingBookings() async =>
      (await _db.fetchIncomingBookings()).map(Booking.fromJson).toList();

  Future<Booking> setBookingStatus(String id, BookingStatus status) async =>
      Booking.fromJson(await _db.setBookingStatus(id, status.name));

  /// The traveller calls their own request off.
  Future<Booking> cancelBooking(String id) async =>
      Booking.fromJson(await _db.cancelBooking(id));

  // --- Meetups ------------------------------------------------------------

  /// Sends the meetup form. The name on it is the account's, so nobody can
  /// introduce themselves under a name they did not register with.
  Future<Meetup> sendMeetupRequest({
    required String localId,
    required String when,
    required String meetingPlace,
    required String message,
  }) async => Meetup.fromJson(
    await _db.sendMeetupRequest(
      localId: localId,
      when: when,
      meetingPlace: meetingPlace,
      message: message,
    ),
  );

  Future<List<Meetup>> fetchMyMeetups() async =>
      (await _db.fetchMyMeetups()).map(Meetup.fromJson).toList();

  Future<List<Meetup>> fetchIncomingMeetups() async =>
      (await _db.fetchIncomingMeetups()).map(Meetup.fromJson).toList();

  Future<Meetup> setMeetupStatus(String id, MeetupStatus status) async =>
      Meetup.fromJson(await _db.setMeetupStatus(id, status.name));

  // --- Chat ---------------------------------------------------------------

  Future<List<ChatThread>> fetchChats() async =>
      (await _db.fetchChats()).map(ChatThread.fromJson).toList();

  Future<List<Message>> fetchMessages(String peerId) async =>
      (await _db.fetchMessages(peerId)).map(Message.fromJson).toList();

  Future<Message> sendMessage(String peerId, String text) async =>
      Message.fromJson(await _db.sendMessage(peerId, text));

  // --- Plans and feedback -------------------------------------------------

  /// The tiers and where to send the transfer.
  Future<PlanCatalog> fetchPlans() async =>
      PlanCatalog.fromJson(await _db.fetchPlans());

  Future<PlanRequest> requestPlan({
    required AccountPlan plan,
    required String note,
  }) async =>
      PlanRequest.fromJson(await _db.requestPlan(plan: plan.name, note: note));

  /// The last request this account made, or null if it never made one.
  Future<PlanRequest?> fetchMyPlanRequest() async {
    final Map<String, dynamic>? request = await _db.fetchMyPlanRequest();
    return request == null ? null : PlanRequest.fromJson(request);
  }

  /// "Here is what I think of the app." About LocalEyes itself, not a guide.
  Future<AppFeedback> sendAppFeedback({
    required String text,
    int? rating,
  }) async =>
      AppFeedback.fromJson(await _db.sendAppFeedback(text: text, rating: rating));

  Future<List<AppFeedback>> fetchMyAppFeedback() async =>
      (await _db.fetchMyAppFeedback()).map(AppFeedback.fromJson).toList();
}
