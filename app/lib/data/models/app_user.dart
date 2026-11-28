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
  final String baseCurrency; // currency for totals
  final bool budgetAlerts; // settings.budgetAlerts
  final String locale; // settings.locale

  /// The uid is the document id, so it is not part of the map.
  /// `createdAt` is set by the repository with the server clock.
  factory AppUser.fromMap(Map<String, dynamic> map, String uid) {
    // The settings are stored as a nested map; use an empty one if missing.
    final Map<String, dynamic> settings = map['settings'] ?? {};

    return AppUser(
      uid: uid,
      email: map['email'] as String,
      displayName: map['displayName'] as String?,
      baseCurrency: map['baseCurrency'] as String,
      budgetAlerts: settings['budgetAlerts'] ?? true,
      locale: settings['locale'] ?? 'en',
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
