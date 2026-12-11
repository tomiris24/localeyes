import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';

import '../models/product.dart';
import '../providers/auth_controller.dart';
import '../screens/product_detail_screen.dart';
import 'store_api.dart';

/// Opens `narxoz://store/product/<id>` on the product it names.
///
/// The scheme is registered in `ios/Runner/Info.plist` and
/// `android/app/src/main/AndroidManifest.xml`; the share sheet on a product
/// copies exactly this link (`Product.deepLink`).
class DeepLinks {
  DeepLinks({
    required this.navigatorKey,
    StoreApi? store,
    AppLinks? links,
  }) : _store = store ?? StoreApi(),
       _links = links ?? AppLinks();

  /// The navigator to push on — a link arrives with no `BuildContext`.
  final GlobalKey<NavigatorState> navigatorKey;

  final StoreApi _store;
  final AppLinks _links;
  StreamSubscription<Uri>? _subscription;

  /// The product id in a link, or null when the link is not one of ours.
  ///
  /// `narxoz://store/product/7` parses as host `store` and path
  /// `/product/7`, so both parts are checked.
  static int? productIdIn(Uri uri) {
    if (uri.scheme != 'narxoz' || uri.host != 'store') return null;
    final List<String> parts = uri.pathSegments;
    if (parts.length != 2 || parts.first != 'product') return null;
    return int.tryParse(parts[1]);
  }

  /// Starts listening. The link that launched the app arrives on the same
  /// stream, so there is nothing else to ask for.
  Future<void> start() async {
    _subscription ??= _links.uriLinkStream.listen(open);
  }

  /// Pushes the product screen for [uri], if it names one.
  Future<void> open(Uri uri) async {
    final int? id = productIdIn(uri);
    if (id == null) return;
    // A link into the app is not a way around the sign-in screen.
    if (AuthController.instance.account == null) return;

    final List<Product> products = await _store.fetchProducts();
    final Product? product = products
        .cast<Product?>()
        .firstWhere((Product? p) => p!.id == id, orElse: () => null);
    if (product == null) return;

    // Not awaited: `push` only completes when the screen is popped again.
    unawaited(
      navigatorKey.currentState?.push(
            MaterialPageRoute<void>(
              builder: (BuildContext context) =>
                  ProductDetailScreen(product: product),
            ),
          ) ??
          Future<void>.value(),
    );
  }

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }
}
