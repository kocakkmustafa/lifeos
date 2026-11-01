// Synthetic Hive files and a mocked secure-storage channel; no production main.
import 'package:integration_test/integration_test.dart';

import '../test/features/quick_add/manual_tracker_acceptance_test.dart'
    as manual;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  manual.registerManualTrackerAcceptanceTests(
    useSyntheticViewport: false,
    onEvidence: (tester, name) async {
      await binding.takeScreenshot(name);
    },
  );
}
