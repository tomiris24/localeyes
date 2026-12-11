import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:localeyes/data/deep_links.dart';
import 'package:localeyes/data/store_api.dart';
import 'package:localeyes/screens/product_detail_screen.dart';

import 'fixtures/seed_data.dart';

/// A store that answers with the catalogue the app ships, without a network.
StoreApi _offlineStore() => StoreApi(
  client: MockClient(
    (http.Request request) async => http.Response(
      File('assets/mock/products.json').readAsStringSync(),
      200,
      headers: <String, String>{'content-type': 'application/json'},
    ),
  ),
);

void main() {
  group('narxoz://store/product/<id>', () {
    test('a product link names its product', () {
      expect(DeepLinks.productIdIn(Uri.parse('narxoz://store/product/7')), 7);
    });

    test('anything else is ignored', () {
      for (final String link in <String>[
        'narxoz://store/product/',
        'narxoz://store/tour/7',
        'narxoz://locals/7',
        'https://narxoz.kz/store/product/7',
        'narxoz://store/product/7/extra',
      ]) {
        expect(
          DeepLinks.productIdIn(Uri.parse(link)),
          isNull,
          reason: link,
        );
      }
    });

    testWidgets('opening one pushes the product screen', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp();

      final GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: key,
          home: const Scaffold(body: Text('the app')),
        ),
      );

      final DeepLinks links = DeepLinks(
        navigatorKey: key,
        store: _offlineStore(),
      );
      await links.open(Uri.parse('narxoz://store/product/1'));
      await tester.pumpAndSettle();

      expect(find.byType(ProductDetailScreen), findsOneWidget);
    });

    testWidgets('a link to a product that is not there changes nothing', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp();

      final GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: key,
          home: const Scaffold(body: Text('the app')),
        ),
      );

      final DeepLinks links = DeepLinks(
        navigatorKey: key,
        store: _offlineStore(),
      );
      await links.open(Uri.parse('narxoz://store/product/9999'));
      await tester.pumpAndSettle();

      expect(find.byType(ProductDetailScreen), findsNothing);
      expect(find.text('the app'), findsOneWidget);
    });
  });
}
