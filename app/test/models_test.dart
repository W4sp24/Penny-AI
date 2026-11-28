import 'package:app/core/money/money.dart';
import 'package:app/data/models/app_user.dart';
import 'package:app/data/models/budget.dart';
import 'package:app/data/models/fx_rate.dart';
import 'package:app/data/models/merchant_rule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppUser round trip keeps settings', () {
    const user = AppUser(
      uid: 'u1',
      email: 'maria@example.com',
      displayName: 'Maria',
      baseCurrency: 'PHP',
      budgetAlerts: false,
      locale: 'fil',
    );
    expect(AppUser.fromMap(user.toMap(), 'u1'), user);
  });

  test('AppUser uses defaults when settings are missing', () {
    final user = AppUser.fromMap(
      {'email': 'a@b.com', 'baseCurrency': 'PHP'},
      'u2',
    );
    expect(user.budgetAlerts, true);
    expect(user.locale, 'en');
    expect(user.displayName, isNull);
  });

  test('Budget round trip rebuilds Money from the base currency', () {
    const budget = Budget(
      month: '2026-11',
      overall: Money(1500000, 'PHP'),
      perCategory: {'food': Money(500000, 'PHP')},
    );
    final copy = Budget.fromMap(budget.toMap(), '2026-11', currency: 'PHP');
    expect(copy, budget);
  });

  test('Budget with no limits stays empty', () {
    final budget = Budget.fromMap({}, '2026-12', currency: 'PHP');
    expect(budget.overall, isNull);
    expect(budget.perCategory, isEmpty);
  });

  test('MerchantRule round trip', () {
    const rule = MerchantRule(merchantKey: 'jollibee', categoryId: 'food');
    expect(MerchantRule.fromMap(rule.toMap(), 'jollibee'), rule);
  });

  group('FxRate', () {
    const fx = FxRate(
      date: '2026-11-29',
      base: 'USD',
      rates: {'PHP': 56.0, 'EUR': 0.8},
    );

    test('round trip', () {
      expect(FxRate.fromMap(fx.toMap(), '2026-11-29'), fx);
    });

    test('convert goes through the base currency', () {
      expect(fx.convert(const Money(1000, 'USD'), 'PHP'), const Money(56000, 'PHP'));
      expect(fx.convert(const Money(56000, 'PHP'), 'USD'), const Money(1000, 'USD'));
    });

    test('convert throws when a rate is missing', () {
      expect(() => fx.convert(const Money(100, 'JPY'), 'PHP'), throwsArgumentError);
    });
  });
}
