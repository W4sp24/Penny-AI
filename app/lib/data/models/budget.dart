/// users/{uid}/budgets/{yyyy-MM}
class Budget {
  const Budget({
    required this.month,
    this.overallLimitMinor,
    this.categoryLimits = const {},
  });

  final String month; // yyyy-MM
  final int? overallLimitMinor;
  final Map<String, int> categoryLimits; // categoryId -> limit in minor units

  // TODO: fromFirestore / toFirestore.
}
