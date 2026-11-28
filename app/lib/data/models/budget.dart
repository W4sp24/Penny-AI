import 'package:equatable/equatable.dart';

import '../../core/money/money.dart';

/// users/{uid}/budgets/{yyyy-MM}
class Budget extends Equatable {
  const Budget({
    required this.month,
    this.overall,
    this.perCategory = const {},
  });

  final String month; // yyyy-MM, also the document id
  final Money? overall; // one overall monthly limit
  final Map<String, Money> perCategory; // categoryId -> limit

  
  factory Budget.fromMap(
    Map<String, dynamic> map,
    String month, {
    required String currency,
  }) {
    final overallMinor = map['overallLimitMinor'] as num?;
    final limits = (map['categoryLimits'] as Map<String, dynamic>?) ?? const {};
    return Budget(
      month: month,
      overall: overallMinor == null ? null : Money(overallMinor.toInt(), currency),
      perCategory: {
        for (final e in limits.entries)
          e.key: Money((e.value as num).toInt(), currency),
      },
    );
  }

  Map<String, dynamic> toMap() => {
        'overallLimitMinor': overall?.minor,
        'categoryLimits': {
          for (final e in perCategory.entries) e.key: e.value.minor,
        },
      };

  @override
  List<Object?> get props => [month, overall, perCategory];
}
