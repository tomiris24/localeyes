import 'package:flutter_test/flutter_test.dart';

import 'package:localeyes/models/account.dart';

/// A paid tier is evidence that somebody really paid, so the only thing the
/// app may do with it is read it. These tests pin down how it is read, and
/// that nothing in the client can invent one.
void main() {
  group('Account plan', () {
    test('an account with no plan on it is Listed, not paid', () {
      final Account account = Account.fromJson(<String, dynamic>{
        'id': 'u1',
        'name': 'Aidana K.',
        'email': 'aidana@narxoz.kz',
        'role': 'guide',
      });

      expect(account.plan, AccountPlan.free);
      expect(account.plan.isPaid, isFalse);
      expect(account.plan.label, 'Listed');
      expect(account.planSince, isNull);
    });

    test('a paid plan is read with the date it started', () {
      final Account account = Account.fromJson(<String, dynamic>{
        'id': 'u2',
        'name': 'Yerlan T.',
        'email': 'yerlan@narxoz.kz',
        'role': 'guide',
        'plan': 'pro',
        'planSince': '2026-12-01T10:00:00.000Z',
      });

      expect(account.plan, AccountPlan.pro);
      expect(account.plan.isPaid, isTrue);
      expect(account.plan.label, 'Pro');
      expect(account.planSince, DateTime.utc(2026, 12, 1, 10));
    });

    test('a plan the server does not know falls back to Listed', () {
      final Account account = Account.fromJson(<String, dynamic>{
        'id': 'u3',
        'name': 'Dana S.',
        'email': 'dana@narxoz.kz',
        'role': 'guide',
        'plan': 'enterprise',
      });

      expect(account.plan, AccountPlan.free);
    });

    test('a paid tier is read with the date it runs out', () {
      final Account account = Account.fromJson(<String, dynamic>{
        'id': 'u5',
        'name': 'Aigerim B.',
        'email': 'aigerim@narxoz.kz',
        'role': 'guide',
        'plan': 'pro',
        'planSince': '2026-12-01T10:00:00.000Z',
        'planUntil': '2099-01-01T10:00:00.000Z',
      });

      expect(account.isPlanActive, isTrue);
      expect(account.planStatusLine, contains('no auto-renewal'));
    });

    test('a tier whose period is over stops being active', () {
      final Account account = Account.fromJson(<String, dynamic>{
        'id': 'u6',
        'name': 'Nurlan Z.',
        'email': 'nurlan@narxoz.kz',
        'role': 'guide',
        'plan': 'pro',
        'planSince': '2026-10-01T10:00:00.000Z',
        'planUntil': '2026-11-01T10:00:00.000Z',
      });

      // The payment was real, so the tier keeps its name — it just bought a
      // month that has passed.
      expect(account.plan, AccountPlan.pro);
      expect(account.isPlanActive, isFalse);
      expect(account.planStatusLine, contains('ended on'));
    });

    test('the proof of payment never reaches the app', () {
      // `planProof` is a transaction id kept for the record. The server does
      // not put it in `toPublic()`, and nothing in the client reads it.
      final Account account = Account.fromJson(<String, dynamic>{
        'id': 'u4',
        'name': 'Bek A.',
        'email': 'bek@narxoz.kz',
        'role': 'guide',
        'plan': 'studio',
        'planProof': 'KASPI-TX-0001',
      });

      expect(account.plan, AccountPlan.studio);
      expect(account.toString().contains('KASPI-TX-0001'), isFalse);
    });
  });
}
