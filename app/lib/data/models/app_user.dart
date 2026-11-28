/// users/{uid}
class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    this.displayName,
    required this.baseCurrency,
  });

  final String uid;
  final String email;
  final String? displayName;
  final String baseCurrency;

  // TODO: settings { budgetAlerts, locale }, fromFirestore / toFirestore.
}
