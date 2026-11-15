// Isolated synthetic AES Hive files; mocked secure storage; no production main.
import 'dart:io' show Platform;

import 'package:integration_test/integration_test.dart';

import '../test/features/categories/tracker_entry_editor_recovery_test.dart'
    as editor;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  editor.registerTrackerEntryEditorRecoveryTests(
    useSyntheticViewport: false,
    onEvidence: (tester, name) async {
      // Android: takeScreenshot icin convertFlutterSurfaceToImage gerekir ve bu
      // API 37 emulatorunde asiliyor; kanit goruntusu yalniz iOS'ta alinir.
      if (Platform.isAndroid) return;
      await binding.takeScreenshot(name);
    },
  );
}
