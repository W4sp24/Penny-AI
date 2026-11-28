import 'package:equatable/equatable.dart';

/// users/{uid}
class AppUser extends Equatable {
  const AppUser({
    required this.uid,
    required this.email,
    this.displayName,
    required this.baseCurrency,
    this.budgetAlerts = true,
    this.locale = 'en',
  });

  final String uid;
  final String email;
  final String? displayName;
  final String baseCurrency; // currency for totals, budgets and reports
  final bool budgetAlerts; // settings.budgetAlerts
  final String locale; // settings.locale

  /// The uid is the document id, so it is not part of the map.
  /// `createdAt` is set by the repository with the server clock.
  factory AppUser.fromMap(Map<String, dynamic> map, String uid) {
    final settings = (map['settings'] as Map<String, dynamic>?) ?? const {};
    return AppUser(
      uid: uid,
      email: map['email'] as String,
      displayName: map['displayName'] as String?,
      baseCurrency: map['baseCurrency'] as String,
      budgetAlerts: (settings['budgetAlerts'] as bool?) ?? true,
      locale: (settings['locale'] as String?) ?? 'en',
    );
  }

  Map<String, dynamic> toMap() => {
        'email': email,
        'displayName': displayName,
        'baseCurrency': baseCurrency,
        'settings': {'budgetAlerts': budgetAlerts, 'locale': locale},
      };

  @override
  List<Object?> get props =>
      [uid, email, displayName, baseCurrency, budgetAlerts, locale];
}
