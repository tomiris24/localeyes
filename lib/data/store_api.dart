import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';
import 'mock_backend.dart';

/// A request that did not end with a usable list of products.
///
/// Carries a message already written for the screen, so the UI never has to
/// turn a failure into English itself.
class StoreException implements Exception {
  const StoreException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The gear catalogue — the one list in the app that is fetched over HTTP.
///
/// It asks the public Fake Store API, and falls back to the copy that ships
/// in `assets/mock/products.json` when the phone has no connection, so a demo
/// never depends on the room's Wi-Fi.
class StoreApi {
  StoreApi({MockBackend? backend, http.Client? client})
    : _db = backend ?? MockBackend.instance,
      _client = client ?? http.Client();

  static final Uri _productsUrl = Uri.parse(
    'https://fakestoreapi.com/products',
  );

  /// How long we wait before falling back. Without it a dead connection would
  /// leave the spinner turning.
  static const Duration _timeout = Duration(seconds: 10);

  /// Set to true to show the error state with its Retry button on demand.
  static bool failNext = false;

  final MockBackend _db;
  final http.Client _client;

  Future<List<Product>> fetchProducts() async {
    if (failNext) {
      failNext = false;
      throw const StoreException(
        "Couldn't reach the store. Check your connection and retry.",
      );
    }

    try {
      final http.Response response = await _client
          .get(_productsUrl)
          .timeout(_timeout);
      if (response.statusCode == 200) {
        final Object? decoded = jsonDecode(response.body);
        if (decoded is List) {
          return decoded
              .whereType<Map<String, dynamic>>()
              .map(Product.fromJson)
              .toList();
        }
      }
    } on Object {
      // Offline, a timeout, or a shape we did not expect: the bundled copy
      // below is a better answer than an empty screen.
    }

    return (await _db.fetchProducts()).map(Product.fromJson).toList();
  }

  void dispose() => _client.close();
}
