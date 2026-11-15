// Synthetic network and in-memory database only; never calls production main.
// The same source assertions run on host and on an isolated iOS simulator.
import 'dart:io' show Platform;

import 'package:integration_test/integration_test.dart';

import '../test/core/ai_gateway_test.dart' as client;
import '../test/features/today/ai_gateway_journal_test.dart' as journal;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  journal.registerAiJournalGatewayTests(
    useSyntheticViewport: false,
    onEvidence: (tester, name) async {
      // Android: takeScreenshot icin convertFlutterSurfaceToImage gerekir ve bu
      // API 37 emulatorunde asiliyor; kanit goruntusu yalniz iOS'ta alinir.
      if (Platform.isAndroid) return;
      await binding.takeScreenshot(name);
    },
  );
  client.main();
}
