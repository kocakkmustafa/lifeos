import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'BYOK-RED-01 release sources contain no compiled provider credential channel',
    () {
      const forbidden = [
        'HUGGINGFACE_TOKEN',
        'COINGECKO_API_KEY',
        'FINNHUB_API_KEY',
      ];
      for (final path in [
        'scripts/build_store.sh',
        'scripts/run_device.sh',
        'lib/main.dart',
        'lib/features/brain/integrations/flutter_gemma_local_ai_service.dart',
      ]) {
        final body = File(path).readAsStringSync();
        for (final name in forbidden) {
          expect(body, isNot(contains(name)), reason: '$path compiles $name');
        }
      }
    },
  );
}
