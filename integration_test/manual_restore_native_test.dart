// Synthetic AES Hive fixture only; no production main/account/provider/keychain.
import 'package:integration_test/integration_test.dart';

import '../test/features/categories/tracker_entry_restore_test.dart' as restore;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  restore.registerTrackerEntryRestoreTests(
    useSyntheticViewport: false,
    includeWriterTests: false,
    onEvidence: (tester, name) async {
      await binding.takeScreenshot(name);
    },
  );
}
