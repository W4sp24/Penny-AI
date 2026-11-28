import 'package:app/data/models/app_user.dart';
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
}
