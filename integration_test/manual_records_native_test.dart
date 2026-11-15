// Synthetic Hive files and a mocked secure-storage channel; no production main.
import 'dart:io' show Platform;

import 'package:integration_test/integration_test.dart';

import '../test/features/quick_add/manual_tracker_acceptance_test.dart'
    as manual;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  manual.registerManualTrackerAcceptanceTests(
    useSyntheticViewport: false,
    onEvidence: (tester, name) async {
      // Android: takeScreenshot icin convertFlutterSurfaceToImage gerekir ve bu
      // API 37 emulatorunde asiliyor; kanit goruntusu yalniz iOS'ta alinir.
      if (Platform.isAndroid) return;
      await binding.takeScreenshot(name);
    },
  );
}
