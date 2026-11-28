import 'package:equatable/equatable.dart';

/// users/{uid}/merchantRules/{merchantKey}, learned from user corrections (FR-18).
class MerchantRule extends Equatable {
  const MerchantRule({required this.merchantKey, required this.categoryId});

  final String merchantKey; // also the document id
  final String categoryId;

  factory MerchantRule.fromMap(Map<String, dynamic> map, String merchantKey) {
    return MerchantRule(
      merchantKey: merchantKey,
      categoryId: map['categoryId'] as String,
    );
  }

  Map<String, dynamic> toMap() => {'categoryId': categoryId};

  @override
  List<Object?> get props => [merchantKey, categoryId];
}
