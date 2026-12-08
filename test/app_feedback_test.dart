import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'package:localeyes/bloc/auth/auth_cubit.dart';
import 'package:localeyes/data/api_client.dart';
import 'package:localeyes/data/auth_api.dart';
import 'package:localeyes/main.dart';
import 'package:localeyes/screens/app_feedback_screen.dart';
import 'package:localeyes/screens/auth_screen.dart';
import 'package:localeyes/state/auth_controller.dart';
import 'package:localeyes/widgets/app_bottom_nav.dart';

import 'fixtures/seed_data.dart';

Future<void> _pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(const LocalEyesApp());
  await tester.pumpAndSettle();
}

Future<void> _openMessages(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(AppBottomNav),
      matching: find.text('Profile'),
    ),
  );
  await tester.pumpAndSettle();

  await tester.dragUntilVisible(
    find.text('Messages'),
    find.byType(Scrollable).first,
    const Offset(0, -120),
  );
  await tester.pumpAndSettle();

  await tester.tap(find.text('Messages'));
  await tester.pumpAndSettle();
}

void main() {
  group('Feedback about the app', () {
    testWidgets('it is reachable from Messages', (WidgetTester tester) async {
      await SeedData.installApp(accountName: 'Madina T.');
      await _pumpApp(tester);
      await _openMessages(tester);

      expect(find.text('LocalEyes team'), findsOneWidget);

      await tester.tap(find.text('Tell us what you think of the app'));
      await tester.pumpAndSettle();

      expect(find.byType(AppFeedbackScreen), findsOneWidget);
    });

    testWidgets('what is written comes back as sent', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp(accountName: 'Madina T.');
      // Tall enough that the form and what it sends are on screen together.
      await _pumpApp(tester, size: const Size(500, 1400));
      await _openMessages(tester);
      await tester.tap(find.text('Tell us what you think of the app'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField),
        'The map is clear, but I could not find the catalog.',
      );
      await tester.tap(find.text('Send to the team'));
      await tester.pumpAndSettle();

      expect(find.text('What you have sent'), findsOneWidget);
      expect(
        find.text('The map is clear, but I could not find the catalog.'),
        findsOneWidget,
      );
    });

    testWidgets('an empty box is refused', (WidgetTester tester) async {
      await SeedData.installApp(accountName: 'Madina T.');
      await _pumpApp(tester);
      await _openMessages(tester);
      await tester.tap(find.text('Tell us what you think of the app'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Send to the team'));
      await tester.pumpAndSettle();

      // Nothing was sent, so the history section never appears.
      expect(find.text('What you have sent'), findsNothing);
    });
  });

  group('No buttons that only look like buttons', () {
    testWidgets('the sign-in screen offers no social providers', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp(accountName: 'Madina T.');
      final AuthController auth = AuthController(
        api: AuthApi(client: ApiClient.shared),
      );

      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ChangeNotifierProvider<AuthController>.value(
          value: auth,
          child: BlocProvider<AuthCubit>(
            create: (BuildContext context) => AuthCubit(session: auth),
            child: const MaterialApp(home: AuthScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AuthScreen), findsOneWidget);
      expect(find.text('or continue with'), findsNothing);
      expect(find.text('Google'), findsNothing);
      expect(find.byIcon(Icons.apple), findsNothing);
    });

    testWidgets('a tour cover has no share button', (
      WidgetTester tester,
    ) async {
      await SeedData.installApp(accountName: 'Madina T.');
      await _pumpApp(tester);

      final Finder tour = find.text(
        'Kolsai Lakes: slow hike to the second lake',
      );
      await tester.dragUntilVisible(
        tour,
        find.byType(Scrollable).first,
        const Offset(0, -160),
      );
      await tester.pumpAndSettle();
      await tester.tap(tour.first);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.ios_share_rounded), findsNothing);
    });
  });
}
