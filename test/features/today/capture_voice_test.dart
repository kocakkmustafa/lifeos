// F1.1 — kayıt çubuğunda ses: metin alana yazılır, otomatik gönderilmez.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/today/widgets/capture_bar.dart';
import 'package:lifeos/features/z_raporu/domain/services/voice_recording_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _FakeVoice extends VoiceRecordingService {
  _FakeVoice({this.available = true, this.transcript = ''});

  final bool available;
  final String transcript;
  final locales = <String>[];
  int stops = 0;
  bool disposed = false;

  @override
  Future<bool> initialize() async => available;

  @override
  Future<SpeechListenResult> startListening({required String localeId}) async {
    locales.add(localeId);
    return available
        ? SpeechListenResult.requested
        : SpeechListenResult.unavailable;
  }

  @override
  Future<String> stopListening() async {
    stops++;
    return transcript;
  }

  @override
  Future<void> dispose() async => disposed = true;
}

Widget _harness(_FakeVoice voice) => ProviderScope(
  child: MaterialApp(
    locale: const Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: CaptureBar(createVoiceService: () => voice)),
  ),
);

void main() {
  testWidgets('konuş → durdur: metin alana yazılır, onay sayfası açılmaz', (
    tester,
  ) async {
    final voice = _FakeVoice(transcript: '7 saat uyudum, su 500 ml');
    await tester.pumpWidget(_harness(voice));
    await tester.enterText(find.byType(TextField), 'kahve 45 tl');

    await tester.tap(find.byIcon(Icons.mic_none_rounded));
    await tester.pump();
    expect(voice.locales.single, 'tr');
    expect(find.byIcon(Icons.stop_circle_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.stop_circle_outlined));
    await tester.pump();
    expect(voice.stops, 1);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'kahve 45 tl, 7 saat uyudum, su 500 ml');
    expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);
    // Gönderim kullanıcının işi: hiçbir onay sayfası kendiliğinden açılmaz.
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('ses kullanılamıyorsa nazik bilgi verilir, metin korunur', (
    tester,
  ) async {
    final voice = _FakeVoice(available: false);
    await tester.pumpWidget(_harness(voice));
    await tester.enterText(find.byType(TextField), 'su 500');

    await tester.tap(find.byIcon(Icons.mic_none_rounded));
    await tester.pump();
    expect(find.textContaining('Sesli giriş'), findsOneWidget);
    expect(find.byIcon(Icons.stop_circle_outlined), findsNothing);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'su 500');
  });

  testWidgets('çubuk kapanınca ses servisi kapatılır', (tester) async {
    final voice = _FakeVoice();
    await tester.pumpWidget(_harness(voice));
    await tester.tap(find.byIcon(Icons.mic_none_rounded));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    expect(voice.disposed, isTrue);
  });
}
