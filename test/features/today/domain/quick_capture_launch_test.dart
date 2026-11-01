// FK7 — hızlı kayıt bağlantısı ve tek seferlik ses isteği.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/today/domain/quick_capture_launch.dart';

void main() {
  test('yalnız lifeos://capture?voice=1 sesli kaydı açar', () {
    expect(isVoiceCaptureUri(Uri.parse(kQuickCaptureUri)), isTrue);
    expect(
      isVoiceCaptureUri(Uri.parse('lifeos://capture?voice=1&homeWidget')),
      isTrue,
    );
    expect(isVoiceCaptureUri(Uri.parse('lifeos://capture')), isFalse);
    expect(isVoiceCaptureUri(Uri.parse('io.supabase.lifeos://reset')), isFalse);
    expect(isVoiceCaptureUri(null), isFalse);
  });

  test('istek bir kez tüketilir', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final n = c.read(voiceCaptureRequestProvider.notifier);
    expect(n.pending, isFalse);
    n.request();
    expect(n.pending, isTrue);
    expect(n.consume(), isTrue);
    expect(n.consume(), isFalse);
    n.request();
    expect(n.consume(), isTrue);
  });
}
