import 'package:cloud_functions/cloud_functions.dart';

import '../../core/config/emulator_config.dart';

/// The Python callable functions (SRS section 8).
class FunctionsService {
  FirebaseFunctions get _functions =>
      FirebaseFunctions.instanceFor(region: EmulatorConfig.functionsRegion);

  HttpsCallable get scanReceipt => _functions.httpsCallable('scan_receipt');
  HttpsCallable get parseQuickAdd => _functions.httpsCallable('parse_quick_add');
}
