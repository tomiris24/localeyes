import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'local_store.dart';

/// A request the backend refused, with a message already written for a screen.
class ApiException implements Exception {
  const ApiException(this.message, {this.code});

  final String message;

  /// Set when the case has a name the screen reacts to, e.g. `email_taken`.
  final String? code;

  @override
  String toString() => message;
}

/// The backend, inside the app.
///
/// The demo rows are JSON files in `assets/mock/` — the same data the server
/// used to seed MongoDB with — and everything somebody creates (accounts,
/// tours, bookings, meetups, messages) is kept here and written to
/// `SharedPreferences`, so it is still there after the app is killed.
///
/// Rows are plain JSON maps on purpose: the screens keep building their models
/// with the same `fromJson` factories, and nothing above this file knows the
/// server is gone.
class MockBackend {
  MockBackend._();

  static MockBackend instance = MockBackend._();

  /// Bumped when the seed files change, so an old copy on a phone is replaced.
  static const String _storageKey = 'mock_db_v1';

  /// A short pause before each answer, so the loading states on the screens
  /// are real. Tests set it to zero.
  static Duration delay = const Duration(milliseconds: 250);

  /// How a seed file is read. Swapped in tests, which have no asset bundle.
  static Future<String> Function(String name) readSeed =
      (String name) => rootBundle.loadString('assets/mock/$name.json');

  // --- The tables ---------------------------------------------------------

  List<Json> tours = <Json>[];
  List<Json> locals = <Json>[];
  List<Json> spots = <Json>[];
  List<Json> catalog = <Json>[];
  List<Json> products = <Json>[];
  List<Json> accounts = <Json>[];
  List<Json> bookings = <Json>[];
  List<Json> meetups = <Json>[];
  List<Json> messages = <Json>[];
  List<Json> feedback = <Json>[];
  List<Json> planRequests = <Json>[];
  Json taxonomy = <String, dynamic>{};
  Json plans = <String, dynamic>{};

  /// The rows the catalog goes back to on "Reset catalog".
  List<Json> _catalogSeed = <Json>[];

  /// Who is signed in — what the session token used to say.
  String? currentAccountId;

  /// The last code "mailed" by the forgot-password form, by email address.
  final Map<String, String> resetCodes = <String, String>{};

  bool _loaded = false;
  int _nextId = 1;

  // --- Loading and saving -------------------------------------------------

  /// Reads the seed files once, then lays anything saved on this phone on top.
  Future<void> init() async {
    if (_loaded) return;
    _loaded = true;

    tours = await _readSeedList('tours');
    locals = await _readSeedList('locals');
    spots = await _readSeedList('spots');
    catalog = await _readSeedList('catalog');
    products = await _readSeedList('products');
    // Two accounts to sign in with during a demo, so nobody has to register
    // on stage. Anything registered afterwards sits next to them.
    accounts = await _readSeedList('accounts');
    taxonomy = await _readSeedObject('taxonomy');
    plans = await _readSeedObject('plans');
    _catalogSeed = _copyAll(catalog);

    _restore();
  }

  /// Back to "nothing has happened yet", so the next [init] re-reads the
  /// seed files. Tests call it between cases.
  void reset() {
    _loaded = false;
    _nextId = 1;
    currentAccountId = null;
    accounts = <Json>[];
    tours = <Json>[];
    locals = <Json>[];
    catalog = <Json>[];
    bookings = <Json>[];
    meetups = <Json>[];
    messages = <Json>[];
    feedback = <Json>[];
    planRequests = <Json>[];
    resetCodes.clear();
  }

  Future<List<Json>> _readSeedList(String name) async {
    final Object? data = jsonDecode(await readSeed(name));
    return <Json>[
      for (final Object? row in data as List<Object?>) row as Json,
    ];
  }

  Future<Json> _readSeedObject(String name) async =>
      jsonDecode(await readSeed(name)) as Json;

  /// The tables somebody can change. The rest is read from the bundle every
  /// launch, so editing a seed file is enough to change the demo data.
  void _restore() {
    final String? raw = LocalStore.prefs.getString(_storageKey);
    if (raw == null) return;
    try {
      final Json saved = jsonDecode(raw) as Json;
      tours = _listOf(saved['tours'], tours);
      locals = _listOf(saved['locals'], locals);
      catalog = _listOf(saved['catalog'], catalog);
      accounts = _listOf(saved['accounts'], accounts);
      bookings = _listOf(saved['bookings'], bookings);
      meetups = _listOf(saved['meetups'], meetups);
      messages = _listOf(saved['messages'], messages);
      feedback = _listOf(saved['feedback'], feedback);
      planRequests = _listOf(saved['planRequests'], planRequests);
      _nextId = saved['nextId'] as int? ?? 1;
    } catch (_) {
      // A copy written by an older build is not worth a crash: seed data only.
      LocalStore.prefs.remove(_storageKey);
    }
  }

  void _save() {
    LocalStore.prefs.setString(
      _storageKey,
      jsonEncode(<String, Object?>{
        'tours': tours,
        'locals': locals,
        'catalog': catalog,
        'accounts': accounts,
        'bookings': bookings,
        'meetups': meetups,
        'messages': messages,
        'feedback': feedback,
        'planRequests': planRequests,
        'nextId': _nextId,
      }),
    );
  }

  List<Json> _listOf(Object? value, List<Json> fallback) => value is List
      ? <Json>[for (final Object? row in value) row as Json]
      : fallback;

  // --- Small helpers ------------------------------------------------------

  /// Every answer goes through here: a pause, then the work. One place to
  /// change if the demo needs to feel slower or faster.
  ///
  /// With [delay] at zero the answer is a plain future rather than a timer,
  /// because a widget test only advances timers while it pumps.
  Future<T> _answer<T>(T Function() work) => delay == Duration.zero
      ? Future<T>.value(work())
      : Future<T>.delayed(delay, work);

  /// Ids for rows made on the phone. The prefixes are longer than the seed
  /// files' (`t1`, `l1`, `c1`) so a new row can never take an existing id.
  String _id(String prefix) => '$prefix${_nextId++}';

  List<Json> _copyAll(List<Json> rows) =>
      <Json>[for (final Json row in rows) Json.of(row)];

  Json _requireAccount() {
    final Json? account = _accountOrNull(currentAccountId);
    if (account == null) throw const ApiException('Sign in first');
    return account;
  }

  Json? _accountOrNull(String? id) {
    if (id == null) return null;
    for (final Json account in accounts) {
      if (account['id'] == id) return account;
    }
    return null;
  }

  Json _row(List<Json> table, String id, String missing) {
    for (final Json row in table) {
      if (row['id'] == id) return row;
    }
    throw ApiException(missing);
  }

  /// What the app may see of an account: everything except the password.
  Json _publicAccount(Json account) =>
      Json.of(account)..remove('password');

  // --- Accounts -----------------------------------------------------------

  Future<Json> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) => _answer(() {
    final String address = email.trim().toLowerCase();
    final bool taken = accounts.any((Json a) => a['email'] == address);
    if (taken) {
      throw const ApiException(
        'An account with this email already exists. Sign in instead.',
        code: 'email_taken',
      );
    }

    final Json account = <String, dynamic>{
      'id': _id('user-'),
      'name': name.trim(),
      'email': address,
      'password': password,
      'role': role,
      'interests': <String>[],
      'savedTourIds': <String>[],
      'savedLocalIds': <String>[],
      'plan': 'free',
      'memberSince': DateTime.now().toIso8601String(),
    };
    accounts.add(account);
    currentAccountId = account['id'] as String;
    _save();
    return _publicAccount(account);
  });

  Future<Json> signIn({required String email, required String password}) =>
      _answer(() {
        final String address = email.trim().toLowerCase();
        for (final Json account in accounts) {
          if (account['email'] == address && account['password'] == password) {
            currentAccountId = account['id'] as String;
            return _publicAccount(account);
          }
        }
        throw const ApiException('Wrong email or password');
      });

  /// The account behind a token kept from last time. The token is the id —
  /// there is no server to sign anything.
  Future<Json> accountForToken(String token) => _answer(() {
    final Json? account = _accountOrNull(token);
    if (account == null) throw const ApiException('Signed out');
    currentAccountId = account['id'] as String;
    return _publicAccount(account);
  });

  /// The code a real backend would have mailed. Always the same one here:
  /// the answer may not differ between an address that has an account and one
  /// that does not, or it becomes a way of listing who is registered.
  static const String demoResetCode = '424242';

  Future<String> forgotPassword(String email) => _answer(() {
    resetCodes[email.trim().toLowerCase()] = demoResetCode;
    return demoResetCode;
  });

  Future<Json> resetPassword({
    required String email,
    required String code,
    required String password,
  }) => _answer(() {
    final String address = email.trim().toLowerCase();
    if (resetCodes[address] != code) {
      throw const ApiException('That code is wrong or has expired.');
    }
    for (final Json account in accounts) {
      if (account['email'] == address) {
        account['password'] = password;
        resetCodes.remove(address);
        currentAccountId = account['id'] as String;
        _save();
        return _publicAccount(account);
      }
    }
    throw const ApiException('That code is wrong or has expired.');
  });

  Future<Json> updateAccount(Json changes) => _answer(() {
    final Json account = _requireAccount();
    changes.forEach((String key, Object? value) {
      if (value != null) account[key] = value;
    });
    if (changes['name'] != null) _renameEverywhere(account);
    _save();
    return _publicAccount(account);
  });

  /// A name is copied onto the rows that quote it — a booking, a meetup, a
  /// tour's guide block — so renaming has to reach them too.
  void _renameEverywhere(Json account) {
    final String id = account['id'] as String;
    final String name = account['name'] as String;

    for (final Json booking in bookings) {
      if (booking['travellerId'] == id) booking['travellerName'] = name;
    }
    for (final Json meetup in meetups) {
      if (meetup['travellerId'] == id) meetup['travellerName'] = name;
    }
    for (final Json message in messages) {
      if (message['fromId'] == id) message['fromName'] = name;
      if (message['toId'] == id) message['toName'] = name;
    }
    for (final Json tour in tours) {
      if (tour['ownerId'] != id) continue;
      final Json? guide = tour['guide'] as Json?;
      if (guide != null) guide['name'] = name;
    }
    for (final Json person in locals) {
      if (person['accountId'] == id) person['name'] = name;
    }
  }

  Future<void> saveSaved({
    required List<String> tourIds,
    required List<String> localIds,
  }) => _answer(() {
    final Json account = _requireAccount();
    account['savedTourIds'] = tourIds;
    account['savedLocalIds'] = localIds;
    _save();
  });

  /// The right to be forgotten: the account and everything pointing at it.
  Future<void> deleteAccount() => _answer(() {
    final Json account = _requireAccount();
    final String id = account['id'] as String;
    accounts.remove(account);
    tours.removeWhere((Json t) => t['ownerId'] == id);
    bookings.removeWhere(
      (Json b) => b['travellerId'] == id || b['guideId'] == id,
    );
    meetups.removeWhere((Json m) => m['travellerId'] == id);
    messages.removeWhere((Json m) => m['fromId'] == id || m['toId'] == id);
    feedback.removeWhere((Json f) => f['userId'] == id);
    planRequests.removeWhere((Json p) => p['userId'] == id);
    locals.removeWhere((Json l) => l['accountId'] == id);
    currentAccountId = null;
    _save();
  });

  void signOut() => currentAccountId = null;

  // --- Tours --------------------------------------------------------------

  Future<List<Json>> fetchTours({
    String? category,
    String? query,
    String? ownerId,
  }) => _answer(() {
    final String text = (query ?? '').trim().toLowerCase();
    return tours.where((Json tour) {
      if (category != null &&
          category != 'All' &&
          tour['category'] != category) {
        return false;
      }
      if (ownerId != null &&
          ownerId.isNotEmpty &&
          tour['ownerId'] != ownerId) {
        return false;
      }
      if (text.isEmpty) return true;
      final String haystack =
          '${tour['title']} ${tour['area']} ${tour['summary']}'.toLowerCase();
      return haystack.contains(text);
    }).toList();
  });

  Future<Json> fetchTour(String id) =>
      _answer(() => _row(tours, id, 'That tour is gone.'));

  /// Publishes a tour. The guide block is filled in from the signed-in
  /// account, so a tour cannot claim to be run by somebody else.
  Future<Json> createTour(Json draft) => _answer(() {
    final Json account = _requireAccount();
    if (account['role'] != 'guide') {
      throw const ApiException('Only a guide publishes tours.');
    }
    final Json tour = Json.of(draft)
      ..['id'] = _id('tour-')
      ..['ownerId'] = account['id']
      ..['rating'] = 0
      ..['reviewCount'] = 0
      ..['reviews'] = <Json>[]
      ..['guide'] = <String, dynamic>{
        'id': account['id'],
        'name': account['name'],
        'languages': account['languages'] ?? <String>[],
        'bio': account['bio'] ?? '',
        'rating': 0,
        'tourCount': tours.where((Json t) => t['ownerId'] == account['id']).length + 1,
        'responseTime': 'new guide',
        'isVerified': account['isVerified'] ?? false,
      };
    tours.insert(0, tour);
    _save();
    return tour;
  });

  Future<Json> updateTour(String id, Json changes) => _answer(() {
    final Json account = _requireAccount();
    final Json tour = _row(tours, id, 'That tour is gone.');
    if (tour['ownerId'] != account['id']) {
      throw const ApiException('That is not your tour.');
    }
    tour.addAll(changes);
    _save();
    return tour;
  });

  Future<void> deleteTour(String id) => _answer(() {
    final Json account = _requireAccount();
    final Json tour = _row(tours, id, 'That tour is gone.');
    if (tour['ownerId'] != account['id']) {
      throw const ApiException('That is not your tour.');
    }
    tours.remove(tour);
    _save();
  });

  /// A review is earned: it needs a confirmed booking that has not been
  /// reviewed yet.
  Future<Json> addReview(
    String tourId, {
    required int rating,
    required String text,
    required String country,
  }) => _answer(() {
    final Json account = _requireAccount();
    final Json tour = _row(tours, tourId, 'That tour is gone.');

    final Json? booking = bookings.cast<Json?>().firstWhere(
      (Json? b) =>
          b!['tourId'] == tourId &&
          b['travellerId'] == account['id'] &&
          b['status'] == 'confirmed' &&
          b['reviewedAt'] == null,
      orElse: () => null,
    );
    if (booking == null) {
      throw const ApiException(
        'Reviews come from travellers the guide has confirmed.',
      );
    }
    booking['reviewedAt'] = DateTime.now().toIso8601String();

    final List<Json> reviews = <Json>[
      <String, dynamic>{
        'author': account['name'],
        'country': country,
        'rating': rating,
        'timeAgo': 'just now',
        'text': text,
      },
      ..._listOf(tour['reviews'], <Json>[]),
    ];
    tour['reviews'] = reviews;
    tour['reviewCount'] = reviews.length;
    tour['rating'] = _average(reviews);
    _save();
    return tour;
  });

  double _average(List<Json> reviews) {
    if (reviews.isEmpty) return 0;
    double sum = 0;
    for (final Json review in reviews) {
      sum += (review['rating'] as num? ?? 0).toDouble();
    }
    return double.parse((sum / reviews.length).toStringAsFixed(1));
  }

  // --- Locals, spots, catalog, taxonomy -----------------------------------

  Future<List<Json>> fetchLocals() => _answer(() => locals);

  Future<List<Json>> fetchSpots() => _answer(() => spots);

  Future<List<Json>> fetchCatalog() => _answer(() => catalog);

  Future<Json> fetchTaxonomy() => _answer(() => taxonomy);

  Future<Json> fetchPlans() => _answer(() => plans);

  Future<List<Json>> fetchProducts() => _answer(() => products);

  /// Pull-to-refresh invents one row, the way the server did.
  Future<Json> addCatalogItem() => _answer(() {
    final Json sample = _catalogSeed[catalog.length % _catalogSeed.length];
    final Json item = <String, dynamic>{
      'id': _id('item-'),
      'title': 'New: ${sample['title']}',
      'category': sample['category'],
      'rating': sample['rating'],
      'price': sample['price'],
      'isNew': true,
    };
    catalog.insert(0, item);
    _save();
    return item;
  });

  Future<List<Json>> resetCatalog() => _answer(() {
    catalog = _copyAll(_catalogSeed);
    _save();
    return catalog;
  });

  Future<void> deleteCatalogItem(String id) => _answer(() {
    catalog.removeWhere((Json item) => item['id'] == id);
    _save();
  });

  /// UNDO after a swipe: the same row, with the id it had.
  Future<Json> restoreCatalogItem(Json item) => _answer(() {
    catalog.insert(0, Json.of(item));
    _save();
    return item;
  });

  /// "Become a local": publishes the profile the Locals tab lists.
  Future<Json> publishLocalProfile(Json profile) => _answer(() {
    final Json account = _requireAccount();
    final String id = (account['localId'] as String?) ?? _id('local-');
    final Json person = Json.of(profile)
      ..['id'] = id
      ..['accountId'] = account['id']
      ..['memberSince'] = account['memberSince'] ?? 'this year';
    // A profile may introduce the person by a shorter name, but never by
    // somebody else's: the account's name is the fallback.
    person['name'] = (profile['name'] as String?)?.trim().isNotEmpty ?? false
        ? profile['name']
        : account['name'];
    locals
      ..removeWhere((Json l) => l['id'] == id)
      ..insert(0, person);
    account['localId'] = id;
    _save();
    return person;
  });

  // --- Bookings -----------------------------------------------------------

  /// What the cart sends: one request per tour in it. The price is read off
  /// the tour here, so the phone cannot name its own.
  Future<List<Json>> requestBookings(List<Json> items) => _answer(() {
    final Json account = _requireAccount();
    final List<Json> made = <Json>[];
    for (final Json item in items) {
      final Json tour = _row(tours, item['tourId'] as String, 'That tour is gone.');
      final int guests = (item['guests'] as num? ?? 1).toInt();
      final int maxGuests = (tour['maxGuests'] as num? ?? 8).toInt();

      // The two rules the guide's side depends on.
      if (tour['ownerId'] == account['id']) {
        throw const ApiException('This is your own tour.');
      }
      if (guests < 1 || guests > maxGuests) {
        throw ApiException('This tour takes up to $maxGuests travellers.');
      }
      final Json booking = <String, dynamic>{
        'id': _id('booking-'),
        'tourId': tour['id'],
        'tourTitle': tour['title'],
        'guideId': tour['ownerId'] ?? '',
        'travellerId': account['id'],
        'travellerName': account['name'],
        'date': item['date'],
        'guests': guests,
        'total': (tour['pricePerPerson'] as num).toDouble() * guests,
        'status': 'pending',
        'reviewedAt': null,
        'createdAt': DateTime.now().toIso8601String(),
      };
      bookings.insert(0, booking);
      made.add(booking);
    }
    _save();
    return made;
  });

  Future<List<Json>> fetchMyBookings() => _answer(() {
    final Json account = _requireAccount();
    return bookings
        .where((Json b) => b['travellerId'] == account['id'])
        .toList();
  });

  /// What came in for the tours this guide runs.
  Future<List<Json>> fetchIncomingBookings() => _answer(() {
    final Json account = _requireAccount();
    return bookings.where((Json b) => b['guideId'] == account['id']).toList();
  });

  Future<Json> setBookingStatus(String id, String status) => _answer(() {
    final Json account = _requireAccount();
    final Json booking = _row(bookings, id, 'That request is gone.');
    if (booking['guideId'] != account['id']) {
      throw const ApiException('Only the guide answers a request.');
    }
    booking['status'] = status;
    _save();
    return booking;
  });

  /// The traveller calls their own request off.
  Future<Json> cancelBooking(String id) => _answer(() {
    final Json account = _requireAccount();
    final Json booking = _row(bookings, id, 'That request is gone.');
    if (booking['travellerId'] != account['id']) {
      throw const ApiException('That is not your request.');
    }
    booking['status'] = 'cancelled';
    _save();
    return booking;
  });

  // --- Meetups ------------------------------------------------------------

  Future<Json> sendMeetupRequest({
    required String localId,
    required String when,
    required String meetingPlace,
    required String message,
  }) => _answer(() {
    final Json account = _requireAccount();
    final Json meetup = <String, dynamic>{
      'id': _id('meetup-'),
      'localId': localId,
      'travellerId': account['id'],
      'travellerName': account['name'],
      'when': when,
      'meetingPlace': meetingPlace,
      'message': message,
      'status': 'pending',
    };
    meetups.insert(0, meetup);
    _save();
    return meetup;
  });

  Future<List<Json>> fetchMyMeetups() => _answer(() {
    final Json account = _requireAccount();
    return meetups
        .where((Json m) => m['travellerId'] == account['id'])
        .toList();
  });

  /// The requests addressed to this account's own local profile.
  Future<List<Json>> fetchIncomingMeetups() => _answer(() {
    final Json account = _requireAccount();
    final String? localId = account['localId'] as String?;
    if (localId == null) return <Json>[];
    return meetups.where((Json m) => m['localId'] == localId).toList();
  });

  Future<Json> setMeetupStatus(String id, String status) => _answer(() {
    _requireAccount();
    final Json meetup = _row(meetups, id, 'That request is gone.');
    meetup['status'] = status;
    _save();
    return meetup;
  });

  // --- Chat ---------------------------------------------------------------

  /// One row per person this account has written to or heard from.
  Future<List<Json>> fetchChats() => _answer(() {
    final Json account = _requireAccount();
    final String me = account['id'] as String;
    final Map<String, Json> threads = <String, Json>{};

    for (final Json message in messages) {
      final bool mine = message['fromId'] == me;
      if (!mine && message['toId'] != me) continue;
      final String peerId =
          (mine ? message['toId'] : message['fromId']) as String;
      threads[peerId] = <String, dynamic>{
        'peerId': peerId,
        'peerName': mine ? message['toName'] : message['fromName'],
        'lastText': message['text'],
        'lastAt': message['createdAt'],
        'unread': 0,
      };
    }
    return threads.values.toList();
  });

  Future<List<Json>> fetchMessages(String peerId) => _answer(() {
    final Json account = _requireAccount();
    final String me = account['id'] as String;
    return messages
        .where(
          (Json m) =>
              (m['fromId'] == me && m['toId'] == peerId) ||
              (m['fromId'] == peerId && m['toId'] == me),
        )
        .toList();
  });

  Future<Json> sendMessage(String peerId, String text) => _answer(() {
    final Json account = _requireAccount();
    final Json message = <String, dynamic>{
      'id': _id('message-'),
      'fromId': account['id'],
      'fromName': account['name'],
      'toId': peerId,
      'toName': _nameFor(peerId),
      'text': text,
      'createdAt': DateTime.now().toIso8601String(),
    };
    messages.add(message);
    _save();
    return message;
  });

  String _nameFor(String accountId) {
    final Json? account = _accountOrNull(accountId);
    if (account != null) return account['name'] as String;
    for (final Json person in locals) {
      if (person['accountId'] == accountId || person['id'] == accountId) {
        return person['name'] as String;
      }
    }
    return 'Somebody';
  }

  // --- Plans and feedback -------------------------------------------------

  /// "I have paid for this tier." Nothing is granted by it: somebody matches
  /// it against the transfer by hand.
  Future<Json> requestPlan({required String plan, required String note}) =>
      _answer(() {
        final Json account = _requireAccount();
        if (account['role'] != 'guide') {
          throw const ApiException('Only a guide pays for a tier.');
        }
        final bool open = planRequests.any(
          (Json r) => r['userId'] == account['id'] && r['status'] == 'pending',
        );
        if (open) {
          throw const ApiException(
            'You already have a request waiting. We will come back to you.',
            code: 'request_open',
          );
        }
        final Json request = <String, dynamic>{
          'id': _id('plan-'),
          'userId': account['id'],
          'plan': plan,
          'note': note,
          'status': 'pending',
          'createdAt': DateTime.now().toIso8601String(),
        };
        planRequests.insert(0, request);
        _save();
        return request;
      });

  Future<Json?> fetchMyPlanRequest() => _answer(() {
    final Json account = _requireAccount();
    for (final Json request in planRequests) {
      if (request['userId'] == account['id']) return request;
    }
    return null;
  });

  Future<Json> sendAppFeedback({required String text, int? rating}) =>
      _answer(() {
        final Json account = _requireAccount();
        final Json entry = <String, dynamic>{
          'id': _id('feedback-'),
          'userId': account['id'],
          'text': text,
          'rating': rating,
          'createdAt': DateTime.now().toIso8601String(),
        };
        feedback.insert(0, entry);
        _save();
        return entry;
      });

  Future<List<Json>> fetchMyAppFeedback() => _answer(() {
    final Json account = _requireAccount();
    return feedback.where((Json f) => f['userId'] == account['id']).toList();
  });
}

/// One row, the way a database would keep it.
typedef Json = Map<String, dynamic>;
