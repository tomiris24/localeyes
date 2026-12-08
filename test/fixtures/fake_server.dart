import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:localeyes/data/api_client.dart';
import 'package:localeyes/data/localeyes_api.dart';
import 'package:localeyes/state/data_store.dart';

/// The REST API of `server/`, answered in memory from the seed files.
///
/// Widget tests cannot reach MongoDB, but they should not fake the data layer
/// away either: the app still encodes a request, decodes JSON and builds its
/// models. Only the socket is replaced.
class FakeServer {
  FakeServer() {
    _catalog = _seedList('catalog');
    _tours = _seedList('tours');
    _locals = _seedList('locals');
  }

  /// The titles the real server hands out on pull-to-refresh, in the same
  /// order — a test can say which one it expects to see.
  static const List<String> generatedTitles = <String>[
    'Big Almaty Lake before the crowds',
    'Night market and late supper',
    'Medeu steps at dusk',
    'Street art in the western districts',
    'Butakovka waterfall, easy pace',
    'Apple orchards of Alatau',
  ];

  static const List<String> _generatedCategories = <String>[
    'Mountains',
    'Food',
    'City walk',
    'Culture',
    'Photography',
  ];

  late List<Map<String, dynamic>> _catalog;
  late List<Map<String, dynamic>> _tours;
  late List<Map<String, dynamic>> _locals;
  List<Map<String, dynamic>> _bookings = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _meetups = <Map<String, dynamic>>[];

  /// The reset code outstanding per address. The real one mails six random
  /// digits; this one is fixed so a test can type it.
  final Map<String, String> _codes = <String, String>{};
  Map<String, Object?>? _planRequest;

  /// What the account has written about the app, newest first — the real
  /// `feedback` collection, in a list.
  final List<Map<String, dynamic>> _feedback = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> _chatLines = <Map<String, dynamic>>[];
  int _created = 0;

  /// The accounts this fake server knows, by email — the same one-per-email
  /// rule the real `users` collection has.
  final Map<String, Map<String, dynamic>> _users =
      <String, Map<String, dynamic>>{};

  static List<Map<String, dynamic>> _seedList(String name) =>
      (jsonDecode(File('server/seed/$name.json').readAsStringSync())
              as List<Object?>)
          .cast<Map<String, dynamic>>()
          .map((Map<String, dynamic> item) => <String, dynamic>{...item})
          .toList();

  static Map<String, dynamic> _seedObject(String name) =>
      jsonDecode(File('server/seed/$name.json').readAsStringSync())
          as Map<String, dynamic>;

  DataStore buildStore() => DataStore(
    api: LocalEyesApi(client: ApiClient(client: client())),
  );

  /// Puts an account in place, so a test can sign in without registering
  /// first.
  void addAccount({
    required String name,
    required String email,
    required String password,
    String role = 'traveller',
  }) {
    // Adding the same address twice would hand it a new id and detach it from
    // everything it already owns, so an existing account is left alone.
    if (_users.containsKey(email.toLowerCase())) return;
    _users[email.toLowerCase()] = <String, dynamic>{
      'id': 'u${_users.length + 1}',
      'name': name,
      'email': email.toLowerCase(),
      'password': password,
      'role': role,
      'interests': <String>[],
      'savedTourIds': <String>[],
      'savedLocalIds': <String>[],
      'localId': null,
    };
  }

  http.Client client() => MockClient((http.Request request) async {
    final String path = request.url.path.replaceFirst('/api', '');

    if (path.startsWith('/auth')) return _auth(request, path);
    if (path == '/uploads') {
      return _json(<String, String>{
        'path': '/uploads/${_chatLines.length + 1}.png',
      }, status: 201);
    }
    if (path.startsWith('/chats')) return _chats(request, path);
    if (path.startsWith('/plans')) return _plans(request, path);
    if (path.startsWith('/feedback')) return _feedbackRoute(request, path);
    if (path == '/events') {
      return _json(<String, bool>{'ok': true}, status: 201);
    }
    if (path.startsWith('/me') ||
        path.startsWith('/bookings') ||
        path.startsWith('/meetups')) {
      return _account(request, path);
    }

    if (path == '/tours' || path.startsWith('/tours/')) {
      return _tours_(request, path);
    }

    if (request.method == 'GET') {
      return switch (path) {
        '/locals' => _json(_locals),
        '/spots' => _json(_seedList('spots')),
        '/catalog' => _json(_catalog),
        '/taxonomy' => _json(_seedObject('taxonomy')),
        _ => _notFound(),
      };
    }

    if (request.method == 'POST' && path == '/catalog/reset') {
      _catalog = _seedList('catalog');
      return _json(_catalog);
    }

    if (request.method == 'POST' && path == '/catalog') {
      final Map<String, dynamic> body =
          jsonDecode(request.body) as Map<String, dynamic>;
      final int i = _created % generatedTitles.length;
      _created++;
      final Map<String, dynamic> item = <String, dynamic>{
        'id': body['id'] ?? 'c-new-$_created',
        'title': body['title'] ?? generatedTitles[i],
        'category':
            body['category'] ??
            _generatedCategories[i % _generatedCategories.length],
        'rating': body['rating'] ?? 4.6,
        'price': body['price'] ?? 40,
        'isNew': body['id'] == null,
      };
      _catalog = <Map<String, dynamic>>[item, ..._catalog];
      return _json(item, status: 201);
    }

    if (request.method == 'DELETE' && path.startsWith('/catalog/')) {
      final String id = path.substring('/catalog/'.length);
      _catalog = _catalog
          .where((Map<String, dynamic> item) => item['id'] != id)
          .toList();
      return http.Response('', 204);
    }

    if (request.method == 'POST' && path.endsWith('/meetups')) {
      final Map<String, dynamic> body = request.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(request.body) as Map<String, dynamic>;
      final Map<String, dynamic> sent = <String, dynamic>{
        '_id': 'm-${_meetups.length + 1}',
        'localId': path.split('/')[2],
        'travellerId': _userFor(request)?['id'],
        'travellerName': _userFor(request)?['name'],
        'when': body['when'],
        'meetingPlace': body['meetingPlace'],
        'message': body['message'],
        'status': 'pending',
      };
      _meetups = <Map<String, dynamic>>[..._meetups, sent];
      return _json(sent, status: 201);
    }

    return _notFound();
  });

  /// The tours collection, with the ownership rules the real server has.
  Future<http.Response> _tours_(http.Request request, String path) async {
    final Map<String, dynamic>? user = _userFor(request);
    final Map<String, dynamic> body = request.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;

    if (request.method == 'GET' && path == '/tours') {
      final String? ownerId = request.url.queryParameters['ownerId'];
      if (ownerId == null) return _json(_tours);
      return _json(
        _tours
            .where((Map<String, dynamic> tour) => tour['ownerId'] == ownerId)
            .toList(),
      );
    }

    if (request.method == 'POST' && path == '/tours') {
      if (user == null) {
        return _json(<String, String>{
          'error': 'Sign in to continue',
        }, status: 401);
      }
      if (user['role'] != 'guide') {
        return _json(<String, String>{
          'error': 'Only a guide can publish a tour',
        }, status: 403);
      }
      final Map<String, dynamic> tour = <String, dynamic>{
        ...body,
        'id': 't-${_tours.length + 1}',
        'ownerId': user['id'],
        'rating': 0,
        'reviewCount': 0,
        'reviews': <Object?>[],
        'guide': <String, dynamic>{
          'id': user['id'],
          'name': user['name'],
          'yearsOfExperience': 0,
          'languages': <String>[],
          'rating': 0,
          'tourCount': 1,
          'responseTime': 'new on LocalEyes',
          'bio': '',
          'isVerified': false,
        },
      };
      _tours = <Map<String, dynamic>>[..._tours, tour];
      return _json(tour, status: 201);
    }

    if (request.method == 'POST' && path.endsWith('/reviews')) {
      final String tourId = path
          .replaceFirst('/tours/', '')
          .replaceFirst('/reviews', '');
      final int index = _tours.indexWhere(
        (Map<String, dynamic> t) => t['id'] == tourId,
      );
      if (index < 0) return _notFound();

      final int booking = _bookings.indexWhere(
        (Map<String, dynamic> b) =>
            b['tourId'] == tourId &&
            b['travellerId'] == user?['id'] &&
            b['status'] == 'confirmed' &&
            b['reviewedAt'] == null,
      );
      if (booking < 0) {
        return _json(<String, String>{
          'error':
              'Only a traveller with a confirmed booking can review this tour',
          'code': 'no_booking',
        }, status: 403);
      }

      final List<Object?> reviews = <Object?>[
        ...(_tours[index]['reviews'] as List<Object?>? ?? <Object?>[]),
        <String, dynamic>{
          'author': user!['name'],
          'country': body['country'],
          'rating': body['rating'],
          'timeAgo': 'just now',
          'text': body['text'],
        },
      ];
      final Map<String, dynamic> updated = <String, dynamic>{
        ..._tours[index],
        'reviews': reviews,
        'reviewCount': reviews.length,
        'rating': body['rating'],
      };
      _tours = <Map<String, dynamic>>[..._tours]..[index] = updated;
      _bookings = <Map<String, dynamic>>[..._bookings];
      _bookings[booking] = <String, dynamic>{
        ..._bookings[booking],
        'reviewedAt': DateTime.now().toIso8601String(),
      };
      return _json(updated, status: 201);
    }

    final String id = path.replaceFirst('/tours/', '');
    final int index = _tours.indexWhere(
      (Map<String, dynamic> tour) => tour['id'] == id,
    );

    if (request.method == 'GET') {
      if (index < 0) return _notFound();
      return _json(_tours[index]);
    }

    if (index < 0) {
      return _json(<String, String>{'error': 'Tour not found'}, status: 404);
    }
    if (user == null || _tours[index]['ownerId'] != user['id']) {
      return _json(<String, String>{
        'error': 'This tour belongs to another guide',
      }, status: 403);
    }

    if (request.method == 'PUT') {
      final Map<String, dynamic> updated = <String, dynamic>{
        ..._tours[index],
        ...body,
      };
      _tours = <Map<String, dynamic>>[..._tours]..[index] = updated;
      return _json(updated);
    }

    if (request.method == 'DELETE') {
      _tours = <Map<String, dynamic>>[..._tours]..removeAt(index);
      return http.Response('', 204);
    }

    return _notFound();
  }

  /// Every copy of a person's name, brought up to date after a rename.
  void _renameEverywhere(String id, String name) {
    _tours = _tours.map((Map<String, dynamic> tour) {
      if (tour['ownerId'] != id) return tour;
      final Map<String, dynamic> guide = <String, dynamic>{
        ...(tour['guide'] as Map<String, dynamic>? ?? <String, dynamic>{}),
        'name': name,
      };
      return <String, dynamic>{...tour, 'guide': guide};
    }).toList();

    _locals = _locals
        .map(
          (Map<String, dynamic> p) =>
              p['ownerId'] == id ? <String, dynamic>{...p, 'name': name} : p,
        )
        .toList();

    _bookings = _bookings
        .map(
          (Map<String, dynamic> b) => b['travellerId'] == id
              ? <String, dynamic>{...b, 'travellerName': name}
              : b,
        )
        .toList();

    _meetups = _meetups
        .map(
          (Map<String, dynamic> m) => m['travellerId'] == id
              ? <String, dynamic>{...m, 'travellerName': name}
              : m,
        )
        .toList();
  }

  /// The account's own records: the saved lists, the interests, the bookings
  /// and the meetups — with the same ownership rules the real server has.
  Future<http.Response> _account(http.Request request, String path) async {
    final Map<String, dynamic>? user = _userFor(request);
    if (user == null) {
      return _json(<String, String>{
        'error': 'Sign in to continue',
      }, status: 401);
    }
    final Map<String, dynamic> body = request.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;

    if (request.method == 'PUT' && path == '/me/saved') {
      user['savedTourIds'] = _strings(body['tourIds']);
      user['savedLocalIds'] = _strings(body['localIds']);
      return _json(<String, dynamic>{
        'tourIds': user['savedTourIds'],
        'localIds': user['savedLocalIds'],
      });
    }

    if (request.method == 'DELETE' && path == '/me') {
      _users.removeWhere(
        (String email, Map<String, dynamic> account) =>
            account['id'] == user['id'],
      );
      _bookings = _bookings
          .where((Map<String, dynamic> b) => b['travellerId'] != user['id'])
          .toList();
      _meetups = _meetups
          .where((Map<String, dynamic> m) => m['travellerId'] != user['id'])
          .toList();
      _tours = _tours
          .where((Map<String, dynamic> t) => t['ownerId'] != user['id'])
          .toList();
      return http.Response('', 204);
    }

    if (request.method == 'PATCH' && path == '/me') {
      final String? newName = body['name'] as String?;
      for (final String key in <String>['name', 'bio']) {
        if (body[key] != null) user[key] = body[key];
      }
      for (final String key in <String>['interests', 'languages']) {
        if (body[key] != null) user[key] = _strings(body[key]);
      }
      // The server carries a new name into every record that kept a copy of
      // the old one; the fake one does the same, or a test would pass against
      // behaviour the real API does not have.
      if (newName != null) _renameEverywhere(user['id'] as String, newName);
      return _json(<String, dynamic>{'user': _public(user)});
    }

    if (request.method == 'PUT' && path == '/me/local') {
      final String id =
          (user['localId'] as String?) ?? 'l-${_locals.length + 1}';
      user['localId'] = id;
      final Map<String, dynamic> local = <String, dynamic>{
        ...body,
        'id': id,
        'ownerId': user['id'],
      };
      _locals = <Map<String, dynamic>>[
        local,
        ..._locals.where((Map<String, dynamic> p) => p['id'] != id),
      ];
      return _json(local);
    }

    if (request.method == 'GET' && path == '/me/bookings') {
      return _json(
        _bookings
            .where((Map<String, dynamic> b) => b['travellerId'] == user['id'])
            .toList(),
      );
    }

    if (request.method == 'GET' && path == '/me/bookings/incoming') {
      return _json(
        _bookings
            .where((Map<String, dynamic> b) => b['ownerId'] == user['id'])
            .toList(),
      );
    }

    if (request.method == 'POST' && path == '/bookings') {
      final List<Object?> items =
          body['items'] as List<Object?>? ?? <Object?>[];
      if (items.isEmpty) {
        return _json(<String, String>{
          'error': 'The cart is empty',
        }, status: 400);
      }
      final List<Map<String, dynamic>> created = <Map<String, dynamic>>[];
      for (final Object? raw in items) {
        final Map<String, dynamic> item = raw! as Map<String, dynamic>;
        final Map<String, dynamic> tour = _tours.firstWhere(
          (Map<String, dynamic> t) => t['id'] == item['tourId'],
          orElse: () => <String, dynamic>{},
        );
        if (tour.isEmpty) {
          return _json(<String, String>{'error': 'No tour'}, status: 404);
        }
        if (tour['ownerId'] != null && tour['ownerId'] == user['id']) {
          return _json(<String, String>{
            'error': 'This is your own tour',
            'code': 'own_tour',
          }, status: 403);
        }
        final int guests = (item['guests'] as num?)?.toInt() ?? 1;
        final int maxGuests = (tour['maxGuests'] as num?)?.toInt() ?? 8;
        if (guests > maxGuests) {
          return _json(<String, String>{
            'error': 'This tour takes at most $maxGuests people',
            'code': 'too_many_guests',
          }, status: 400);
        }
        final num price = tour['pricePerPerson'] as num? ?? 0;
        created.add(<String, dynamic>{
          '_id': 'b-${_bookings.length + created.length + 1}',
          'tourId': tour['id'],
          'tourTitle': tour['title'],
          'ownerId': tour['ownerId'],
          'travellerId': user['id'],
          'travellerName': user['name'],
          'date': item['date'],
          'guests': guests,
          'total': price * guests,
          'status': 'pending',
        });
      }
      _bookings = <Map<String, dynamic>>[..._bookings, ...created];
      return _json(created, status: 201);
    }

    if (request.method == 'DELETE' && path.startsWith('/bookings/')) {
      final String id = path.replaceFirst('/bookings/', '');
      final int index = _bookings.indexWhere(
        (Map<String, dynamic> b) => b['_id'] == id,
      );
      if (index < 0) return _notFound();
      if (_bookings[index]['travellerId'] != user['id']) {
        return _json(<String, String>{
          'error': 'That booking is not yours',
        }, status: 403);
      }
      final Map<String, dynamic> cancelled = <String, dynamic>{
        ..._bookings[index],
        'status': 'cancelled',
      };
      _bookings = <Map<String, dynamic>>[..._bookings]..[index] = cancelled;
      return _json(cancelled);
    }

    if (request.method == 'PATCH' && path.startsWith('/bookings/')) {
      final String id = path.replaceFirst('/bookings/', '');
      final int index = _bookings.indexWhere(
        (Map<String, dynamic> b) => b['_id'] == id,
      );
      if (index < 0) return _notFound();
      if (_bookings[index]['ownerId'] != user['id']) {
        return _json(<String, String>{
          'error': 'This booking is for another guide',
        }, status: 403);
      }
      final Map<String, dynamic> updated = <String, dynamic>{
        ..._bookings[index],
        'status': body['status'],
      };
      _bookings = <Map<String, dynamic>>[..._bookings]..[index] = updated;
      return _json(updated);
    }

    if (request.method == 'GET' && path == '/me/meetups') {
      return _json(
        _meetups
            .where((Map<String, dynamic> m) => m['travellerId'] == user['id'])
            .toList(),
      );
    }

    if (request.method == 'GET' && path == '/me/meetups/incoming') {
      return _json(
        _meetups
            .where((Map<String, dynamic> m) => m['localId'] == user['localId'])
            .toList(),
      );
    }

    if (request.method == 'PATCH' && path.startsWith('/meetups/')) {
      final String id = path.replaceFirst('/meetups/', '');
      final int index = _meetups.indexWhere(
        (Map<String, dynamic> m) => m['_id'] == id,
      );
      if (index < 0) return _notFound();
      if (_meetups[index]['localId'] != user['localId']) {
        return _json(<String, String>{
          'error': 'This request is for someone else',
        }, status: 403);
      }
      final Map<String, dynamic> updated = <String, dynamic>{
        ..._meetups[index],
        'status': body['status'],
      };
      _meetups = <Map<String, dynamic>>[..._meetups]..[index] = updated;
      return _json(updated);
    }

    return _notFound();
  }

  /// The chat endpoints: one thread per pair of accounts.
  Future<http.Response> _chats(http.Request request, String path) async {
    final Map<String, dynamic>? user = _userFor(request);
    if (user == null) {
      return _json(<String, String>{
        'error': 'Sign in to continue',
      }, status: 401);
    }
    final String me = user['id'] as String;

    if (request.method == 'GET' && path == '/chats') {
      final Map<String, Map<String, dynamic>> threads =
          <String, Map<String, dynamic>>{};
      for (final Map<String, dynamic> message in _chatLines.reversed) {
        if (message['fromId'] != me && message['toId'] != me) continue;
        final String peerId =
            (message['fromId'] == me ? message['toId'] : message['fromId'])
                as String;
        threads.putIfAbsent(
          peerId,
          () => <String, dynamic>{
            'peerId': peerId,
            'peerName': _nameOf(peerId),
            'lastText': message['text'],
            'lastAt': message['createdAt'],
            'unread': 0,
          },
        );
        if (message['toId'] == me && message['readAt'] == null) {
          threads[peerId]!['unread'] = (threads[peerId]!['unread'] as int) + 1;
        }
      }
      return _json(threads.values.toList());
    }

    final String peerId = path.replaceFirst('/chats/', '');

    if (request.method == 'GET') {
      final List<Map<String, dynamic>> thread = _chatLines
          .where(
            (Map<String, dynamic> m) =>
                (m['fromId'] == me && m['toId'] == peerId) ||
                (m['fromId'] == peerId && m['toId'] == me),
          )
          .toList();
      for (final Map<String, dynamic> message in thread) {
        if (message['toId'] == me) message['readAt'] = 'read';
      }
      return _json(thread);
    }

    if (request.method == 'POST') {
      final Map<String, dynamic> body =
          jsonDecode(request.body) as Map<String, dynamic>;
      final String text = (body['text'] as String? ?? '').trim();
      if (text.isEmpty) {
        return _json(<String, String>{
          'error': 'Write something first',
        }, status: 400);
      }
      final Map<String, dynamic> message = <String, dynamic>{
        '_id': 'msg-${_chatLines.length + 1}',
        'fromId': me,
        'fromName': user['name'],
        'toId': peerId,
        'text': text,
        'readAt': null,
        'createdAt': DateTime.now().toIso8601String(),
      };
      _chatLines.add(message);
      return _json(message, status: 201);
    }

    return _notFound();
  }

  String _nameOf(String accountId) => _users.values
      .firstWhere(
        (Map<String, dynamic> u) => u['id'] == accountId,
        orElse: () => <String, dynamic>{'name': 'Somebody'},
      )['name']
      .toString();

  List<String> _strings(Object? value) => value is List
      ? value.map((Object? e) => e.toString()).toList()
      : <String>[];

  /// The account behind `Authorization: Bearer token-<email>`, if any.
  Map<String, dynamic>? _userFor(http.Request request) {
    final String token =
        request.headers['Authorization']?.replaceFirst('Bearer ', '') ?? '';
    if (!token.startsWith('token-')) return null;
    return _users[token.replaceFirst('token-', '')];
  }

  Future<http.Response> _auth(http.Request request, String path) async {
    final Map<String, dynamic> body = request.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;
    final String email = (body['email'] as String? ?? '').toLowerCase();

    if (request.method == 'POST' && path == '/auth/register') {
      if (_users.containsKey(email)) {
        return _json(<String, String>{
          'error':
              'An account with this email already exists. Sign in instead.',
          'code': 'email_taken',
        }, status: 409);
      }
      addAccount(
        name: body['name'] as String? ?? '',
        email: email,
        password: body['password'] as String? ?? '',
        role: body['role'] as String? ?? 'traveller',
      );
      return _json(_session(email), status: 201);
    }

    if (request.method == 'POST' && path == '/auth/login') {
      final Map<String, dynamic>? user = _users[email];
      if (user == null || user['password'] != body['password']) {
        return _json(<String, String>{
          'error': 'Wrong email or password',
        }, status: 401);
      }
      return _json(_session(email));
    }

    // The reset pair, with the real server's two rules: the answer never says
    // whether the address is registered, and a wrong or stale code gets one
    // message whatever is wrong with it.
    if (request.method == 'POST' && path == '/auth/forgot') {
      final Map<String, dynamic>? user = _users[email];
      if (user != null) _codes[email] = '424242';
      return _json(<String, dynamic>{
        'ok': true,
        'message': 'If that address has an account, the code is on its way.',
      });
    }

    if (request.method == 'POST' && path == '/auth/reset') {
      final String password = body['password'] as String? ?? '';
      if (password.length < 6) {
        return _json(<String, String>{
          'error': 'Password must be at least 6 characters',
        }, status: 400);
      }
      final Map<String, dynamic>? user = _users[email];
      if (user == null || _codes[email] == null ||
          _codes[email] != body['code']) {
        return _json(<String, String>{
          'error': 'That code is wrong or has expired',
        }, status: 400);
      }
      user['password'] = password;
      // One use only.
      _codes.remove(email);
      return _json(_session(email));
    }

    if (request.method == 'GET' && path == '/auth/me') {
      final String token =
          request.headers['Authorization']?.replaceFirst('Bearer ', '') ?? '';
      final Map<String, dynamic>? user =
          _users[token.replaceFirst('token-', '')];
      if (user == null) {
        return _json(<String, String>{
          'error': 'Your session has expired',
        }, status: 401);
      }
      return _json(<String, dynamic>{'user': _public(user)});
    }

    return _notFound();
  }

  Map<String, dynamic> _session(String email) => <String, dynamic>{
    'token': 'token-$email',
    'user': _public(_users[email]!),
  };

  Map<String, dynamic> _public(Map<String, dynamic> user) => <String, dynamic>{
    'id': user['id'],
    'name': user['name'],
    'email': user['email'],
    'role': user['role'],
    'interests': user['interests'] ?? <String>[],
    'savedTourIds': user['savedTourIds'] ?? <String>[],
    'savedLocalIds': user['savedLocalIds'] ?? <String>[],
    'localId': user['localId'],
  };

  http.Response _json(Object? body, {int status = 200}) => http.Response(
    jsonEncode(body),
    status,
    headers: <String, String>{'content-type': 'application/json'},
  );

  http.Response _notFound() =>
      _json(<String, String>{'error': 'Not found'}, status: 404);

  /// The tiers, and a guide's claim to have paid for one. Mirrors
  /// `server/src/routes/plans.js`: a claim is only ever recorded, never
  /// granted — the plan on the account does not move.
  /// What the account says about the app itself.
  Future<http.Response> _feedbackRoute(http.Request request, String path) async {
    if (request.method == 'GET' && path == '/feedback/mine') {
      return _json(_feedback);
    }

    if (request.method == 'POST' && path == '/feedback') {
      final Map<String, dynamic> body =
          jsonDecode(request.body) as Map<String, dynamic>;
      final String text = (body['text'] as String? ?? '').trim();
      if (text.length < 2) {
        return _json(<String, Object?>{
          'error': 'Write a sentence first',
        }, status: 400);
      }
      final Map<String, dynamic> entry = <String, dynamic>{
        'id': 'fb-${_feedback.length + 1}',
        'rating': body['rating'],
        'text': text,
        'createdAt': DateTime.now().toIso8601String(),
      };
      _feedback.insert(0, entry);
      return _json(entry, status: 201);
    }

    return _notFound();
  }

  Future<http.Response> _plans(http.Request request, String path) async {
    if (request.method == 'GET' && path == '/plans') {
      return _json(<String, Object?>{
        'plans': <Map<String, Object?>>[
          <String, Object?>{
            'id': 'free',
            'name': 'Listed',
            'price': 0,
            'currency': 'USD',
            'takeRate': 15,
            'summary': 'For a guide trying the platform.',
            'features': <String>['15% of each confirmed booking'],
          },
          <String, Object?>{
            'id': 'pro',
            'name': 'Pro',
            'price': 19,
            'currency': 'USD',
            'takeRate': 10,
            'summary': 'Pays for itself at six bookings a month.',
            'features': <String>['Priority in the feed'],
          },
        ],
        'paymentInstructions': 'Kaspi transfer to +7 700 000 00 00',
      });
    }

    if (request.method == 'GET' && path == '/plans/request') {
      return _json(_planRequest ?? <String, Object?>{});
    }

    if (request.method == 'POST' && path == '/plans/request') {
      final Map<String, dynamic> body =
          jsonDecode(request.body) as Map<String, dynamic>;
      _planRequest = <String, Object?>{
        '_id': 'pr-1',
        'plan': body['plan'],
        'note': body['note'],
        'status': 'pending',
        'createdAt': DateTime.now().toIso8601String(),
      };
      return _json(_planRequest!, status: 201);
    }

    return _notFound();
  }
}
