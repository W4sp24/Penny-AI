/// users/{uid}/merchantRules/{merchantKey}, learned from user corrections (FR-18).
class MerchantRule {
  const MerchantRule({required this.merchantKey, required this.categoryId});

  final String merchantKey;
  final String categoryId;
}
