import 'package:equatable/equatable.dart';

import 'transaction.dart';

/// users/{uid}/categories/{categoryId}
class Category extends Equatable {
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
  final String icon; // icon name, e.g. "restaurant"
  final String color; // hex string, e.g. "#00C27A"
  final TransactionType type; // expense or income
  final bool isDefault; // true for the starter categories

  /// Builds a Category from a Firestore document.
  factory Category.fromMap(Map<String, dynamic> map, String id) {
    return Category(
      id: id,
      name: map['name'] as String,
      icon: map['icon'] as String,
      color: map['color'] as String,
      type: TransactionType.values.byName(map['type'] as String),
      isDefault: map['isDefault'] == true, // missing means false
    );
  }

  /// The id is the document id, so it is not part of the map.
  Map<String, dynamic> toMap() => {
        'name': name,
        'icon': icon,
        'color': color,
        'type': type.name,
        'isDefault': isDefault,
      };

  @override
  List<Object?> get props => [id, name, icon, color, type, isDefault];
}
