import 'transaction.dart';

/// users/{uid}/categories/{categoryId}
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
    this.isDefault = false,
  });

  final String id;
  final String name;
  final String icon;
  final int color;
  final TransactionType type;
  final bool isDefault;

  // TODO: fromFirestore / toFirestore.
}
