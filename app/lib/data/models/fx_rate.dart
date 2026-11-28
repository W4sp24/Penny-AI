/// fxRates/{yyyy-MM-dd}, shared and read-only for users.
class FxRate {
  const FxRate({required this.date, required this.base, required this.rates});

  final String date;
  final String base; // "USD"
  final Map<String, double> rates;

  // TODO: convert(amountMinor, from, to) for FR-08.
}
