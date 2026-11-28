import '../models/fx_rate.dart';

abstract class FxRepository {
  /// Latest fxRates doc; falls back to the cached one offline (FR-08).
  Future<FxRate?> latest();
}
