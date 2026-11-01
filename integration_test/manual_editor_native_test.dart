// Isolated synthetic AES Hive files; mocked secure storage; no production main.
import 'package:integration_test/integration_test.dart';

import '../test/features/categories/tracker_entry_editor_recovery_test.dart'
    as editor;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  editor.registerTrackerEntryEditorRecoveryTests(
    useSyntheticViewport: false,
    onEvidence: (tester, name) async {
      await binding.takeScreenshot(name);
    },
  );
}
